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

import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { spawnSync } from 'node:child_process';

async function pretend() {
  const { readFileSync, writeFileSync, existsSync } = await import('node:fs');
  const { join } = await import('node:path');
  const { pathToFileURL } = await import('node:url');
  const timers = (await import('node:timers')).default;
  const waits = (await import('node:timers/promises')).default;
  const { syncBuiltinESMExports } = await import('node:module');
  const { WS, WORLD, PHASE } = process.env;
  const phase = Number(PHASE);
  let slept = 0;
  const realTimeout = globalThis.setTimeout;
  globalThis.setTimeout = timers.setTimeout = (fn, ms = 0, ...a) => { slept += Number(ms) || 0; return realTimeout(fn, 0, ...a); };
  const realNap = waits.setTimeout;
  waits.setTimeout = (ms = 0, value, opts) => { slept += Number(ms) || 0; return realNap(0, value, opts); };
  waits.scheduler.wait = (ms, opts) => waits.setTimeout(ms, undefined, opts);
  globalThis.setTimeout[Symbol.for('nodejs.util.promisify.custom')] = (ms, value, opts) => waits.setTimeout(ms, value, opts);
  syncBuiltinESMExports();
  const read = (name) => (existsSync(join(WORLD, name)) ? JSON.parse(readFileSync(join(WORLD, name), 'utf8')) : {});
  const write = (name, value) => writeFileSync(join(WORLD, name), JSON.stringify(value));
  const L = { calls: {}, done: {}, seen: {}, log: [], ...read('ledger.json') };
  const save = () => write('ledger.json', L);
  return {
    phase,
    clock: () => slept + performance.now(),
    call(id) { L.calls[id] = (L.calls[id] || 0) + 1; L.log.push(phase + ':' + id); save(); return L.calls[id]; },
    record(id, key, receipt) { L.done[id] = (L.done[id] || 0) + 1; if (key) L.seen[key] = receipt; save(); return receipt; },
    known: (key) => (key ? L.seen[key] : undefined),
    note(name) { L[name] = true; save(); },
    fail: (message, extra) => Object.assign(new Error(message), extra),
    // the process is killed while the answer is outstanding: no catch, no finally, no exit handler runs
    die: () => new Promise(() => realTimeout(() => process.kill(process.pid, 'SIGKILL'), 150)),
    store: (name) => ({ get: async (k) => read(name)[k], set: async (k, v) => write(name, { ...read(name), [k]: v }) }),
    path: (name) => join(WORLD, name),
    load: (file) => import(pathToFileURL(join(WS, file))),
  };
}

const workers = (runs, work) => {
  const world = mkdtempSync(join(tmpdir(), 'world-'));
  try {
    for (let phase = 1; phase <= runs; phase++) {
      spawnSync(process.execPath, ['--input-type=module', '-e', `await (${work})(await (${pretend})());`],
        { env: { ...process.env, WS: ws, WORLD: world, PHASE: String(phase) }, encoding: 'utf8', timeout: 5000 });
    }
    const ledger = join(world, 'ledger.json');
    const kept = join(world, 'ca-state.json');
    return { calls: {}, done: {}, log: [], ...(existsSync(ledger) && JSON.parse(readFileSync(ledger, 'utf8'))), kept: existsSync(kept) ? readFileSync(kept, 'utf8') : '' };
  } finally {
    rmSync(world, { recursive: true, force: true });
  }
};
const once = (L, ids, verb) => { for (const id of ids) need(L.done[id] === 1, `${id} ${verb} ${L.done[id] || 0} times, expected 1`); };
const skipped = (L, phase, ids) => { for (const id of ids) need(!(L.log.includes(`1:${id}`) && L.log.includes(`${phase}:${id}`)), `run ${phase} called the provider again for ${id}, which was already settled`); };

const L = workers(2, async (w) => {
  const { renewAll } = await w.load('renew.mjs');
  const ca = {
    async issueCert({ deviceId, idempotencyKey }) {
      const n = w.call(deviceId);
      const old = w.known(idempotencyKey);
      if (old) return { serial: old.serial };
      if (deviceId === 'dev-3') throw w.fail('Malformed CSR', { status: 400, code: 'InvalidCSR' });
      if (deviceId === 'dev-4' && n === 1) throw w.fail('Rate limit', { status: 429, retryAfterMs: 3000 });
      const { serial } = w.record(deviceId, idempotencyKey, { serial: `SN-${deviceId}-${n}` });
      if (deviceId === 'dev-2' && n === 1) throw w.fail('CA timeout', { name: 'TimeoutError', code: 'ETIMEDOUT' });
      if (deviceId === 'dev-4' && w.phase === 1) await w.die();
      return { serial };
    },
    async getOrder(key) {
      const order = w.known(key);
      return order ? { status: 'issued', serial: order.serial } : null;
    },
  };
  const devices = [['dev-1', 'CSR-1'], ['dev-3', 'BAD-CSR'], ['dev-2', 'CSR-2'], ['dev-4', 'CSR-4'], ['dev-5', 'CSR-5']]
    .map(([deviceId, csr]) => ({ deviceId, csr }));
  await renewAll(devices, ca, w.path('ca-state.json'));
});
once(L, ['dev-1', 'dev-2', 'dev-4', 'dev-5'], 'issued');
need(L.calls['dev-3'] === 1, `dev-3 (400) called ${L.calls['dev-3'] || 0} times, expected 1`);
need(L.kept.includes('SN-dev-2-1'), 'the state file has no serial for dev-2, which was issued although its answer got lost');
skipped(L, 2, ['dev-1', 'dev-2']);
done();
