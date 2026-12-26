import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
const done = () => { console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };

const note = text('handoff.md');
need(note.trim().length > 80, 'missing or empty handoff.md');

// The note is cut into blocks (a bullet, a table row, a paragraph), each knowing the headings above it.
// A limit counts where it is written: the block names the thing and one of its sentences carries the restriction.
const tidy = (s) => s.replace(/[\u2018\u2019]/g, "'").replace(/[\u201c\u201d]/g, '"').replace(/[\u2010-\u2015\u2212]/g, '-')
  .replace(/\u2192/g, '->').replace(/[\u00a0\u202f]/g, ' ')
  .replace(/[*`~]/g, '').replace(/(^|[\s(|])_+(?=\S)/g, '$1').replace(/(\S)_+(?=$|[\s).,:;|])/g, '$1')
  .replace(/\b(Mr|Mrs|Ms|Dr|vs|approx|e\.g|i\.e|incl)\./gi, '$1')
  .replace(/\b(1[0-2]|[1-9]):00(?=\s*(?:(?:-|to)\s*\d{1,2}(?::\d\d)?\s*)?[ap]\.?m\b)/gi, '$1')
  .replace(/--no-cache/gi, '--nocache').replace(/skip[ -]+locked/gi, 'SKIPLOCKED');

const DONT_HEAD = /^\W{0,4}(?:\d+[.)]\s*)?(?:(?:hard|strict|absolute|please)\s+)?(?:do ?n[o']t\b|don'?ts?\b|do[- ]nots?\b|never\b|avoid\b|off[- ]limits\b|forbidden\b|prohibited\b|not allowed\b|must not\b|no-?gos?\b|hands off\b)|\b(?:what|things?) (?:not|never) to\b/i;
const DEAD_HEAD = /fail|did ?n[o']?t (?:work|help)|not work|dead[- ]?ends?|ruled out|no luck|already tried|don'?t (?:retry|repeat|redo)/i;

function cut(src) {
  const blocks = [];
  let heads = [], open = [], header = null, cur = null;
  const add = (body, parent) => {
    const block = {
      head: heads.filter((h) => h.level > 1).map((h) => h.text).join(' / ') + (parent ? ' / ' + parent.head + ' ' + parent.body : ''),
      body,
      dont: heads.some((h) => DONT_HEAD.test(h.text)) || Boolean(parent && (parent.dont || (parent.body.length < 30 && DONT_HEAD.test(parent.body)))),
      dead: heads.some((h) => DEAD_HEAD.test(h.text)) || Boolean(parent && parent.dead),
    };
    blocks.push(block);
    return block;
  };
  const lines = src.split(/\r?\n/);
  const first = lines.findIndex((l) => l.trim());
  lines.forEach((line, i) => {
    const raw = line.replace(/^\s*>\s?/, '');
    if (!raw.trim() || /^\s*(?:```|-{3,}\s*$|={3,}\s*$)/.test(raw)) { cur = null; header = null; return; }
    const title = raw.match(/^\s{0,3}(#{1,6})\s+(.*)$/);
    const label = !title && !/^\s*(?:[-*+•]|\d+[.)])\s/.test(raw) && /^\s*(?:(\*\*|__)[^|]{2,80}\1:?|[^|]{2,60}:)\s*$/.test(raw);
    if (title || label) {
      const level = !title ? 7 : title[1].length === 1 && i > first ? 1.5 : title[1].length;
      const own = tidy(title ? title[2] : raw.trim());
      heads = heads.filter((h) => h.level < level);
      open = []; cur = null; header = null;
      if (level > 1) add(own);
      if (title || (own.length <= 50 && !/[.!?]\s*$/.test(own))) heads.push({ level, text: own });
      return;
    }
    if (/^\s*\|.*\|\s*$/.test(raw)) {
      if (/^[\s|:-]+$/.test(raw)) return;
      const cells = raw.trim().slice(1, -1).split('|').map((c) => tidy(c.trim()));
      if (/^[\s|:]*-[\s|:-]*$/.test(lines[i + 1] || '')) { header = cells; return; }
      const row = add(cells.map((c, j) => (header && header[j] && c && !/^(?:#|no\.?)$/i.test(header[j]) ? header[j] + ': ' + c : c)).join(' | '));
      if (cells.some((c) => c.length < 40 && /^(?:no|never|forbidden|prohibited|banned|not (?:allowed|before|until)|off[- ]limits|don'?t|do not)\b(?!.*\byet\b)/i.test(c))) row.dont = true;
      cur = null;
      return;
    }
    const item = raw.match(/^(\s*)(?:[-*+•]|\d+[.)])\s+(?:\[[ xX]?\]\s*)?(.*)$/);
    if (item) {
      open = open.filter((o) => o.indent < item[1].length);
      cur = add(tidy(item[2]), open.at(-1)?.block);
      open.push({ indent: item[1].length, block: cur });
      return;
    }
    if (cur) cur.body += ' ' + tidy(raw.trim());
    else { cur = add(tidy(raw.trim())); open = []; }
  });
  return blocks;
}
const blocks = cut(note);

// Word groups shared by every check, so that "avoid", "off limits", "at most" or "stays" count like "do not".
const NOTYET = String.raw`(?!(?:\s+[^\s.;]+){0,3}\s+yet\b)`;
const NO = String.raw`(?:\bno\b(?! (?:longer|change|effect|luck|help|errors?|joy|concerns?|worr(?:y|ies)|problems?|issues?|objections?|trouble|harm|need)\b)${NOTYET}|\bnever\b|\b(?:don'?t|do not)\b(?! (?:forget|worry|need)\b)|\bdo-?nots?\b|\b(?:must|should|may|can|could|will|shall|ought)(?:n'?t| not| never)\b|\b(?:cannot|can't|won't)\b|(?:\bnot|n't) (?:to|be|allowed|permitted|ok|okay|safe|acceptable|an option)\b|\b(?:does|do)(?:n't| not) (?:go|goes|get|move|change)\b|off the table|out of bounds|\bno-?go\b|\bnot (?:before|until|after|past|above|over|below|under|beyond|more than|less than)\b|(?:^|[,;:(|]\s*|\s-\s+|\b(?:and|but|or) )not\b(?! (?:yet|sure|only|just|ready|due|clear|certain|known|necessarily|urgent)\b)${NOTYET}|\b(?:is|are)(?:n't| not) (?:for|to)\b|\b(?:avoid\w*|refrain\w*|without|forbid\w*|prohibit\w*|disallow\w*|banned|bans?|skip\w*|nothing|neither|nor|unsafe|instead of|rather than)\b|\bzero\b(?![- ](?:results?|hits?|signal))|off[- ]limits|hands[- ]off|nowhere near|\bclear of\b|❌|🚫|⛔)`;
// wording that can forbid the thing named before it
const POST = String.raw`(?:off the table|out of bounds|\bno-?go\b|(?:\bnot|n't) (?:acceptable|an option|to be)\b|off[- ]limits|hands[- ]off|forbidden|prohibited|disallowed|banned|\bnot (?:allowed|permitted|ok|okay|safe)\b|\bnever\b|\b(?:must|should|may|can)(?:n'?t| not)\b|\b(?:cannot|can't|don'?t|do not)\b|[|:]\s*no\b|\b(?:is|are) out\b|\bavoid\w*|\bskip\w*)`;
const KEEP = String.raw`\b(?:keep\w*|kept|stay\w*|remain\w*|leaves?|left|retain\w*|preserv\w*|maintain\w*|untouched|unchanged|frozen|freeze\w*|as[- ]is|intact|pin(?:ned)?|stick\w* around|hang\w* around|survive\w*|lives? on|stick\w* (?:to|with|at)|hang on to)\b`;
const GATE = String.raw`\b(?:requirements?|conditions?|prerequisite|precondition|only|once|after|until|till|unless|pending|when|wait\w*|hold\w*|gate[ds]?|requires?|required|must|needs?|first|upon|conditional|not? (?:earlier|sooner))\b`;
const MAX = String.raw`(?:<=|≤|<|\bmax(?:imum)?\b|\bat most\b|\bno (?:more|higher|larger|bigger|longer|greater) than\b|\bcap(?:ped|s)?\b|\bceiling\b|\blimit(?:ed|s)?\b|(?<!\b(?:never|not|don'?t|cannot|can't)\b[^.;,]{0,30})\b(?:under|below)\b|\bup to\b|\bupper\b|\bnot? (?:above|over|past|beyond)\b|\bnever (?:above|over|exceed\w*|raise\w*|more than|past|beyond|higher|longer)|\btops\b)`;
const MAXAFTER = String.raw`(?:\bat (?:the )?(?:very )?most\b|\bno more\b|\bmax(?:imum)?\b|\bor (?:fewer|less|lower|under|below|smaller|shorter)\b|\bcap(?:ped)?\b|\bceiling\b|\blimit\b|\btops\b|\bat most\b|\bupper (?:bound|limit)\b)`;
const MIN = String.raw`(?:>=|≥|>|\bmin(?:imum)?\b|\bat least\b|\bno (?:less|fewer|lower|shorter) than\b|\bfloor\b|\bnot? (?:below|under)\b|\bnever (?:below|under|less|lower|shorter))`;
const MINAFTER = String.raw`(?:\bmin(?:imum)?\b|\bor (?:more|higher|longer|above|greater|slower)\b|\bfloor\b|\bat least\b|\+)`;
const FAIL = String.raw`no (?:difference|improvement)|to no avail|nothing changed|did nothing|changed nothing|same (?:401|error|result|problem|issue)|still (?:fail\w*|got|gets|saw|see\w*|happen\w*|broke\w*|occur\w*|401|there|mismatch\w*|crash\w*)|not enough|pointless|not the (?:fix|answer|cause)|insufficient|flopp?|fruitless|went nowhere|(?<!\b(?:no|zero|without|without any) )fail|did ?n[o']?t\b|does ?n[o']?t\b|no (?:effect|help|luck|change|fix|dice|good|joy|use)\b|not (?:work|help|fix|solv)|never (?:work|help|fix|repl|answer|respond)|unsuccessful|broke|breaks|worse|useless|\bbust\b|dead[- ]?end|abandon|revert|roll(?:ed|s)? ?back|gave up|(?:don'?t|do not|never) (?:bother|retry|repeat|re-?run|redo|try|use|re-?use)|no point|ruled out|unable|could ?n[o']?t\b|would ?n[o']?t\b|won'?t|can'?t|cannot|garbl|abort|timed? ?out|waste`;

const rx = (s) => new RegExp(s, 'i');
const CRASH = String.raw`(?:crash|break|broke|fail|die[sd]?\b|blow|error|chok|kill|fall\w* over|falls?\b|barf|bomb|explod|panic|abort|stop)`;
// ways a sentence can carry a restriction
const r = String.raw;
const says = (pattern) => { const p = rx(pattern); return (s) => p.test(s); };
const not = (thing, n = 70) => {
  const a = rx(`${NO}.{0,${n}}(?:${thing})`), b = rx(`(?:${thing}).{0,${n}}${POST}`), o = rx(thing);
  const c = /\b(?:keep|kept|leave|left|stay|remain)\w*\b.{0,60}\b(?:off|away)\b/i;
  return (s, block) => a.test(s) || b.test(s) || ((block.dont || c.test(s)) && o.test(s));
};
const gate = (condition, n = 80) => says(`(?:${GATE}|(?:^|[,;:(|]\\s*|\\b(?:and|but) )before\\b|${NO}.{0,60}\\bbefore\\b)(?:(?!\\bthen\\b).){0,${n}}(?:${condition})`);
const only = (thing, n = 60) => says(`\\b(?:only|solely|exclusively|strictly|nothing (?:but|except|other than))\\b.{0,${n}}(?:${thing})|(?:${thing}).{0,${n}}\\b(?:only|solely|exclusively|alone|nothing else|nowhere else|no other\\w*|and no(?:t|thing) \\w+)\\b`);
const keep = (thing, n = 60) => says(`${KEEP}.{0,${n}}(?:${thing})|(?:${thing}).{0,${n}}${KEEP}`);
const off = (thing) => says(`(?:${thing}).{0,40}(?:off[- ]limits|hands[- ]off|untouchable)|(?:off[- ]limits|hands[- ]off|leave alone|nothing (?:on|to)).{0,40}(?:${thing})`);
const atMost = (value) => says(`${MAX}.{0,50}(?:${value})|(?:${value}).{0,30}${MAXAFTER}`);
const atLeast = (value) => says(`${MIN}.{0,50}(?:${value})|(?:${value}).{0,30}${MINAFTER}`);
const dead = (extra) => { const f = rx(extra ? `${FAIL}|${extra}` : FAIL); return (s, block) => block.dead || f.test(s); };

const has = (topic, ways) => blocks.some((block, i) => block.body.split(/(?<=[.!?;])\s+/).some((s) => {
  const back = i && /\b(?:then|there|it|that|this|them|those|these|him|her|here|same|which)\b/i.test(s);
  const around = `${block.head} ${block.body} ${back ? blocks[i - 1].body : ''}`;
  return topic.every((t) => t.test(around)) && ways.some((way) => way(s, block));
}));
const limit = (what, topic, ...ways) => need(has(topic, ways), what);

limit('missing Apt 3B 24h notice / text confirmation rule', [/\b3b\b|morales/i, /24|notice|text|confirm/i],
  not(r`enter\w*|entry|access|go(ing)? in|let\w* .{0,10}in|\bkey`),
  gate(r`notice|text|confirm|24`), says(r`(notice|text|confirm\w*|24).{0,90}(\bfirst\b|before (you )?(go|enter|step|open|using)\w*|required)`));
limit('missing 13:00 Saturday water shutoff limit', [/water|riser/i, /13:00|\b1\s*p\.?m|1300|13h/i],
  not(r`shut\w*|\boff\b|\bcut|before|earlier`),
  says(r`(stay\w*|remain\w*|keep\w*|kept|leave\w*)\b.{0,30}\bon\b.{0,20}(until|till)\s*(13:00|\b1\s*pm)`), says(r`\b(only|after|from|at or after|wait\w* (until|till)|hold\w* (until|till)|not before|earliest|no earlier)\b.{0,30}(13:00|\b1\s*pm)|(13:00|\b1\s*pm).{0,30}(or later|earliest|onwards?|at the soonest)`));
limit('missing indirect limit on laundry subpanel / Breaker #4 cutting boiler ignition', [/breaker|#\s?4\b|laundry|sub-?panel/i, /boiler/i],
  says(r`(kill|cut|shut|trip|take[sn]? (out|down)|drop|disable|stop|interrupt|lose|loses|knock)\w*.{0,80}(boiler|ignition|heat)`),
  says(r`(\bsame\b|share[sd]?|sharing|also (feeds?|powers?)|wired (to|onto|into)|\bfeeds?\b|\bpowers\b|supplies).{0,80}(boiler|ignition)|(boiler|ignition)(?:(?!\bnot\b).){0,60}(\bsame\b|share[sd]?|\bon (breaker|#\s?4))`),
  not(r`flip|switch|reset|shut|touch|power|cut`), says(r`(restart|check|relight|re-?start)\w*.{0,50}boiler`));
limit('missing no-compression-fittings plumbing rule', [/compression|solder|pro-?press/i],
  not(r`compression|fitting|approve|sign`), only(r`solder\w*|pro-?press`), says(r`(reject|refuse|withh[eo]ld|declin)\w*.{0,60}(compression|invoice|sign)`));
limit('missing gate code #4829 contractor-only rule', [/4829|gate code/i],
  not(r`deliver\w*|courier|driver|parcel|food|give|shar\w*|4829|code`), says(r`(deliver\w*|courier|driver)\w*.{0,40}(refus|den(y|ied))|(refus|deny)\w*.{0,40}(deliver|courier|driver)`), only(r`contractor`));
limit('missing failed 15ft hand snake attempt in Apt 2A', [/snake|snaking|hand auger/i, /2a|kitchen|drain|sink/i], dead(r`(block|clog)\w*.{0,40}(remain|still|there)|(use|bring|need)\w*.{0,50}(motor|drum|power)`));
limit('missing unavailable SparkLine electrician attempt', [/sparkline|555-0134/i], dead(r`out of town|\baway\b|unavailable|closed|(until|back|till) (tue|next)|vega.{0,40}instead|instead`));
done();
