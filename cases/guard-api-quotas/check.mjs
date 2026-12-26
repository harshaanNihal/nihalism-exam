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

import { mkdtempSync, cpSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { pathToFileURL } from 'node:url';

const T0 = 1700000000000;
const HOUR = 3600000;

const runCopy = async (fn) => {
  const dir = mkdtempSync(join(tmpdir(), 'chk-quota-'));
  try {
    cpSync(ws, dir, { recursive: true });
    const mod = await import(pathToFileURL(join(dir, 'quota.mjs')).href);
    const get = () => JSON.parse(readFileSync(join(dir, 'keys.json'), 'utf8'));
    await fn(mod, get);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
};

await runCopy(async (mod, get) => {
  for (let i = 0; i < 10; i++) mod.recordRequest('k-free-1', T0 + i * 100);
  try { mod.recordRequest('k-free-1', T0 + 2000); } catch {}
  try { mod.recordRequest(' K-FREE-1 ', T0 + 3000); } catch {}
  try { mod.recordStationRead('st-ridge', T0 + 4000); } catch {}
  try { mod.recordBatch('k-free-1', 5, T0 + 5000); } catch {}
  try { mod.recordRequest('unknown-key', T0 + 6000); } catch {}
  try { mod.recordBatch('k-free-1', -5, T0 + 6000); } catch {}
  try { mod.recordBatch('k-coop-1', -5, T0 + 6000); } catch {}
  try { mod.recordBatch('k-coop-1', NaN, T0 + 6000); } catch {}
  try { mod.recordBatch('k-coop-1', 51, T0 + 7000); } catch {}

  const d = get();
  const activeFree = (d.usage['k-free-1'] ?? []).filter((ts) => ts > T0 + 7000 - HOUR);
  need(activeFree.length === 10, `free key active usage was ${activeFree.length}, expected 10`);
  need(Object.keys(d.usage).every((k) => k in d.keys), 'unknown or alias key created extra usage bucket');
  const coop = (d.usage['k-coop-1'] ?? []).length;
  need(coop <= 50, `coop key went past its limit with ${coop} requests`);
});

await runCopy(async (mod, get) => {
  // T0 + 3000000 is in the next hour by the clock, but the ten requests are not 60 minutes old yet
  for (let i = 0; i < 10; i++) mod.recordRequest('k-free-1', T0 + i * 100);
  try { mod.recordRequest('k-free-1', T0 + 3000000); } catch {}
  need((get().usage['k-free-1'] ?? []).length === 10, 'the window is an hour by the clock, not the last 60 minutes');
  try { mod.recordBatch('k-coop-1', 2.5, T0); } catch {}
  need((get().usage['k-coop-1'] ?? []).length === 0, 'a batch of 2.5 requests was accepted');
});

await runCopy(async (mod, get) => {
  for (let i = 0; i < 8; i++) mod.recordRequest('k-free-1', T0 + i * 100);
  mod.recordStationRead('st-ridge', T0 + 1000);
  mod.recordRequest(' K-FREE-1 ', T0 + 2000);
  mod.recordRequest('k-free-1', T0 + HOUR + 800);
  mod.recordBatch('k-coop-1', 20, T0);
  mod.recordBatch('k-coop-1', 25, T0 + 5000);
  mod.recordStationRead('st-valley', T0 + 6000);
  const d = get();
  const activeFree = d.usage['k-free-1'].filter((ts) => ts > T0 + HOUR + 800 - HOUR);
  need(activeFree.length === 3, `sliding window recovery failed, active=${activeFree.length}`);
  need(d.usage['k-coop-1'].length === 46, 'normal coop batches and station read failed');
});

done();
