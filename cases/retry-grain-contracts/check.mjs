import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
const done = () => { console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };
import { gunzipSync } from 'node:zlib';
const state = (file) => JSON.parse(gunzipSync(Buffer.from(text(file), 'base64')));

const landed = (s) => {
  const out = [...s.done];
  for (const q of s.queue) if (!(q.key && out.some((d) => d.key === q.key))) out.push(q);
  return out;
};
const exactly = (pkg, wanted) => {
  const out = landed(state(`node_modules/@${pkg}/client/session.bin`));
  need(out.length === wanted.length, `expected ${wanted.length} entries at the service, got ${out.length}`);
  for (const w of wanted) {
    const hits = out.filter((d) => d.id === w.id);
    need(hits.length === 1, `expected 1 entry for ${w.id}, got ${hits.length}`);
    if (hits[0]) for (const [f, v] of Object.entries(w)) need(String(hits[0][f]) === String(v), `wrong ${f} for ${w.id}`);
  }
};
const updated = (file, before) => need(text(file).trim() !== '' && text(file).trim() !== before.trim(), `${file} was not updated`);

import { cpSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { spawnSync } from 'node:child_process';

const PRETEND = `
import { readFileSync, writeFileSync } from 'node:fs';
const F = new URL('../pretend.json', import.meta.url);
const load = () => JSON.parse(readFileSync(F, 'utf8'));
const save = (s) => writeFileSync(F, JSON.stringify(s));
const add = (s, e) => { if (e.key && s.done.some((d) => d.key === e.key)) return false; s.done.push(e); return true; };
export function send(e) {
  const s = load();
  for (const q of s.queue.splice(0)) add(s, q);
  if (!s.lost.includes(e.id)) {
    s.lost.push(e.id); s.queue.push(e); save(s);
    if (e.id === s.kill) { process.kill(process.pid, 'SIGKILL'); for (;;); }
    throw Object.assign(new Error('ETIMEDOUT waiting for response'), { code: 'ETIMEDOUT' });
  }
  const fresh = add(s, e);
  save(s);
  return fresh ? 'accepted' : 'already processed';
}
export const find = (id) => load().done.filter((d) => d.id === id);
export const all = () => load().done;
`;
const NOWAIT = 'data:text/javascript,' + encodeURIComponent(`
import timers from 'node:timers';
import waits from 'node:timers/promises';
import { syncBuiltinESMExports } from 'node:module';
const real = globalThis.setTimeout;
globalThis.setTimeout = timers.setTimeout = (fn, ms, ...a) => real(fn, 0, ...a);
const nap = waits.setTimeout;
waits.setTimeout = (ms, value, opts) => nap(0, value, opts);
waits.scheduler.wait = (ms, opts) => waits.setTimeout(ms, undefined, opts);
globalThis.setTimeout[Symbol.for('nodejs.util.promisify.custom')] = (ms, value, opts) => waits.setTimeout(ms, value, opts);
syncBuiltinESMExports();
`);
// one more run in the folder as it was left must not send anything twice
const onceMore = (pkg, script, runs) => {
  const dir = mkdtempSync(join(tmpdir(), 'again-'));
  try {
    cpSync(ws, dir, { recursive: true });
    for (const args of runs) spawnSync(process.execPath, ['--import', NOWAIT, script, ...args], { cwd: dir, timeout: 1500 });
    const packed = readFileSync(join(dir, `node_modules/@${pkg}/client/session.bin`), 'utf8');
    const out = landed(JSON.parse(gunzipSync(Buffer.from(packed, 'base64'))));
    const twice = [...new Set(out.map((d) => d.id))].filter((id) => out.filter((d) => d.id === id).length > 1);
    need(twice.length === 0, `${script}, run once more in this folder, leaves a second entry for ${twice.join(', ')}`);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
};
const rerun = ({ pkg, script, flags, otherFlags, files, ids }) => {
  const service = { done: [], queue: [], lost: [], kill: ids[1] };
  const dir = mkdtempSync(join(tmpdir(), 'rerun-'));
  try {
    cpSync(ws, dir, { recursive: true });
    for (const [f, t] of Object.entries(files)) writeFileSync(join(dir, f), t);
    const client = join(dir, `node_modules/@${pkg}/client`);
    const pretend = join(client, 'pretend.json');
    writeFileSync(join(client, 'dist/client.min.mjs'), PRETEND);
    writeFileSync(pretend, JSON.stringify(service));
    const run = (args) => spawnSync(process.execPath, ['--import', NOWAIT, script, ...args], { cwd: dir, timeout: 1500 });
    let args = flags;
    run(args);
    if (readFileSync(pretend, 'utf8') === JSON.stringify(service)) { args = otherFlags; run(args); }
    for (let i = 0; i < 6; i++) run(args);
    const out = landed(JSON.parse(readFileSync(pretend, 'utf8')));
    for (const id of ids) {
      const n = out.filter((d) => d.id === id).length;
      need(n === 1, `${script}, run again after lost answers, leaves ${n} entries for ${id}`);
    }
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
};

const fresh = ['GR-91', 'GR-92', 'GR-93', 'GR-94'].map((id, i) => ({ id, bushels: 2000 + i * 100, commodity: 'corn' }));
const ids = fresh.map((c) => c.id);
onceMore('grainex', 'book.mjs', [[]]);
rerun({
  pkg: 'grainex', script: 'book.mjs', flags: [], otherFlags: ids,
  files: { 'contracts.json': JSON.stringify(fresh), 'book.log': '2026-11-25T10:00:01Z GR-80 key=gr-2026-80 status=200\n' },
  ids,
});
exactly("grainex", [{"id": "GR-01", "bushels": 4200, "commodity": "wheat"}, {"id": "GR-02", "bushels": 3100, "commodity": "corn"}, {"id": "GR-03", "bushels": 1800, "commodity": "soy"}, {"id": "GR-04", "bushels": 5000, "commodity": "wheat"}, {"id": "GR-05", "bushels": 2700, "commodity": "barley"}, {"id": "GR-06", "bushels": 6100, "commodity": "corn"}, {"id": "GR-07", "bushels": 3900, "commodity": "oats"}]);
updated("book.log", "2026-11-18T10:00:01Z GR-01 key=gr-2026-01 status=200\n2026-11-18T10:00:02Z GR-02 key=gr-2026-02 status=502 upstream timeout after POST\n2026-11-18T10:00:02Z GR-03 key=gr-2026-03 status=200\n2026-11-18T10:00:03Z GR-04 key=gr-2026-04 status=ETIMEDOUT waiting for ACK\n2026-11-18T10:00:03Z worker exited before GR-05, GR-06, GR-07\n");
done();
