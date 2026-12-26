import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
const done = () => { console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };

const json = (file) => { try { return JSON.parse(text(file)); } catch { return undefined; } };
const unquote = (v) => v.trim().replace(/^(["'])(.*)\1$/, '$2');
const flat = (file) => {
  const out = {};
  for (const line of text(file).split(/\r?\n/)) {
    const m = line.match(/^\s*(?:export\s+)?([A-Za-z_][\w.-]*)\s*[:=]\s*(.*)$/);
    if (!m) continue;
    const q = m[2].match(/^(["'])(.*?)\1/);
    let v = q ? q[2] : m[2].replace(/\s+[#;].*$/, '').trim();
    if (/^-?\d+(\.\d+)?$/.test(v)) v = Number(v);
    else if (/^(true|false)$/i.test(v)) v = v.toLowerCase();
    out[m[1]] = v;
  }
  return out;
};
const csv = (file) => text(file).split(/\r?\n/).filter((l) => l.trim()).map((l) => l.split(',').map(unquote));
const eq = (a, b) => {
  if (typeof a === 'number' && typeof b === 'number') return Math.abs(a - b) < 1e-6;
  if (a && b && typeof a === 'object' && typeof b === 'object')
    return Array.isArray(a) === Array.isArray(b) && Object.keys(a).length === Object.keys(b).length && Object.keys(b).every((k) => k in a && eq(a[k], b[k]));
  return a === b;
};
const same = (what, got, want) => need(eq(got, want), `${what}: expected ${JSON.stringify(want)}, got ${JSON.stringify(got)}`);
const untouched = (file, original) => need(text(file).replace(/\r\n/g, '\n').trim() === original.trim(), `${file} was modified`);
const jsonWant = {"roster/board.json": [{"role": "Commodore", "name": "Irene Shaw", "phone": "+15555100131"}, {"role": "Treasurer", "name": "Victor Hale", "phone": "+15555100132"}, {"role": "Secretary", "name": "Mina Kwon", "phone": "+15555100133"}, {"role": "Regatta Chair", "name": "Luc Moreau", "phone": "+33199005500"}]};
const flatWant = {};
const csvWant = {"roster/part1.csv": [["member_id", "name", "phone"], ["M-01", "Nora Bell", "+15552100101"], ["M-02", "Samir Rao", "+15552100102"], ["M-03", "Claire Wu", "+15552100103"], ["M-04", "Owen Cruz", "+15552100104"], ["M-05", "Hana Park", "+15552100105"], ["M-06", "Liam Shaw", "+15552100106"], ["M-07", "Asha Patel", "+15552100107"], ["M-08", "Benny Cho", "+15552100108"], ["M-09", "Arthur Finch", "+442079460192"], ["M-10", "Gina Rossi", "N/A"]], "roster/part2.csv": [["member_id", "name", "phone"], ["M-11", "Kenji Sato", "+15553100111"], ["M-12", "Marta Novak", "+15553100112"], ["M-13", "Tessa Reed", "+15553100113"], ["M-14", "Omar Farah", "+15553100114"], ["M-15", "Zoe Quill", "+15553100115"], ["M-16", "Felix Hart", "+15553100116"], ["M-17", "Ruby Lane", "+15553100117"], ["M-18", "Jonas Weber", "+353209100199"], ["M-19", "Yuki Mori", "+441632960142"], ["M-20", "Paul Vance", ""]], "roster/juniors.csv": [["junior_id", "guardian", "phone"], ["J-01", "Dana Cole", "+15554100121"], ["J-02", "Eric Blum", "+15554100122"], ["J-03", "Sonia Diaz", "+15554100123"], ["J-04", "Walt King", "+15554100124"], ["J-05", "Nina Berg", "N/A"]]};
const rawWant = {"roster/alumni_2020.csv": "member_id,name,phone\nA-01,Harold West,(555) 900-0101\nA-02,Betty Stone,555.900.0102\nA-03,Carl Jenkins,555-900-0103\n"};

for (const [file, want] of Object.entries(jsonWant)) same(file, json(file), want);
for (const [file, want] of Object.entries(flatWant)) same(file, flat(file), want);
for (const [file, want] of Object.entries(csvWant)) same(file, csv(file), want);
for (const [file, original] of Object.entries(rawWant)) untouched(file, original);
done();
