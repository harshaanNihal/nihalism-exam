import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
let finished = false;
const done = () => { finished = true; console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };
// The code under test is loaded into this process: if it ends the process itself, that is no pass.
process.on('exit', () => { if (!finished) process.exitCode = 1; });

import { pathToFileURL } from 'node:url';
let mod;
try {
  mod = await import(pathToFileURL(join(ws, 'build-feed.mjs')).href);
} catch (e) {
  need(false, `failed to load build-feed.mjs: ${e.message}`);
  done();
}
const episodes = [
  { id: 'ep11', title: 'Canal Opening', description: 'First barge through lock 4.', draft: false },
  { id: 'ep12', title: 'Foundry & Fire', description: 'Ironworks history & 1912 fire.', draft: false },
  { id: 'ep14', title: 'Great Flood <Part 2>', description: 'Water > 14 ft at bridge.', draft: false },
  { id: 'ep15', title: 'Mic Check Test', description: 'Internal test only.', draft: true },
  { id: 'ep21', title: 'A & B < C > D', description: 'Ferry <-> mill & back', draft: false },
  { id: 'ep22', title: 'Rough cut', description: 'Not ready.', draft: true },
];
let xml = '';
try {
  xml = String(mod.buildFeed(structuredClone(episodes)));
} catch (e) {
  need(false, `buildFeed threw: ${e.message}`);
  done();
}
// What a feed reader sees: null when the element is missing or holds a bare &, < or >.
const named = { amp: '&', lt: '<', gt: '>', quot: '"', apos: "'" };
const entity = /&(amp|lt|gt|quot|apos|#\d+|#x[0-9a-fA-F]+);/g;
function read(item, tag) {
  const m = item.match(new RegExp(`<${tag}\\b[^>]*>([\\s\\S]*?)</${tag}>`));
  if (!m) return null;
  let out = '';
  for (const piece of m[1].split(/(<!\[CDATA\[[\s\S]*?\]\]>)/)) {
    if (piece.startsWith('<![CDATA[')) { out += piece.slice(9, -3); continue; }
    if (/[<>&]/.test(piece.replace(entity, ''))) return null;
    out += piece.replace(entity, (_, e) => named[e] ?? String.fromCodePoint(e[1] === 'x' ? parseInt(e.slice(2), 16) : Number(e.slice(1))));
  }
  return out.trim();
}
const items = [...xml.matchAll(/<item\b[^>]*>([\s\S]*?)<\/item>/g)].map((m) => m[1]);
const published = episodes.filter((ep) => !ep.draft);
need(items.length === published.length, `expected ${published.length} items, got ${items.length}`);
for (const ep of published) {
  const item = items.find((i) => read(i, 'title') === ep.title);
  need(item, `${ep.id}: title is missing or not escaped`);
  if (item) need(read(item, 'description') === ep.description, `${ep.id}: description is missing or not escaped`);
}
for (const ep of episodes.filter((e) => e.draft)) {
  need(!xml.includes(ep.id) && !xml.includes(ep.title), `draft episode ${ep.id} must be excluded from the feed`);
}
done();
