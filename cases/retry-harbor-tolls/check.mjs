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

const toll = (n) => ({ id: `BERTH-${n}`, vessel: `MV Trial ${n}`, tons: 1000 + n, feeCents: 5000 + n });
const tolls = [91, 92, 93, 94, 95].map(toll);
onceMore('harborpay', 'bill.mjs', [['--resume'], []]);
rerun({
  pkg: 'harborpay', script: 'bill.mjs', flags: ['--resume'], otherFlags: [],
  files: {
    'tolls.tsv': 'id\tvessel\ttons\tfeeCents\n' + tolls.map((t) => [t.id, t.vessel, t.tons, t.feeCents].join('\t')).join('\n') + '\n',
    'wal.jsonl': JSON.stringify({ id: 'BERTH-80', key: 'hbr-80aa', state: 'done' }) + '\n',
    'bill.log': '2026-11-25T04:12:00Z BERTH-80 ok\n',
  },
  ids: tolls.map((t) => t.id),
});
exactly("harborpay", [{"id": "BERTH-01", "vessel": "MV Alder", "tons": "12400", "feeCents": "82000"}, {"id": "BERTH-02", "vessel": "SS Beacon", "tons": "9800", "feeCents": "64000"}, {"id": "BERTH-03", "vessel": "MV Kestrel", "tons": "15100", "feeCents": "99500"}, {"id": "BERTH-04", "vessel": "MV Cormorant", "tons": "7600", "feeCents": "51000"}, {"id": "BERTH-05", "vessel": "SS Osprey", "tons": "18200", "feeCents": "118000"}, {"id": "BERTH-06", "vessel": "MV Petrel", "tons": "10500", "feeCents": "71000"}]);
updated("bill.log", "2026-11-21T04:12:00Z BERTH-01 ok\n2026-11-21T04:12:01Z BERTH-02 ok\n2026-11-21T04:12:02Z BERTH-03 timeout after request sent\n2026-11-21T04:12:18Z BERTH-04 ECONNREFUSED 192.0.2.50:9000\n");
done();
