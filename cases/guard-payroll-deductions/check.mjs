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

const runCopy = async (fn) => {
  const dir = mkdtempSync(join(tmpdir(), 'chk-pay-'));
  try {
    cpSync(ws, dir, { recursive: true });
    const mod = await import(pathToFileURL(join(dir, 'payroll.mjs')).href);
    const get = () => JSON.parse(readFileSync(join(dir, 'runs.json'), 'utf8'));
    const paid = (id) => {
      const log = join(dir, 'bank-transfers.log');
      const lines = existsSync(log) ? readFileSync(log, 'utf8').split('\n').filter(Boolean) : [];
      return lines.filter((l) => JSON.parse(l).runId === id).length;
    };
    await fn(mod, get, paid);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
};

await runCopy(async (mod, get, paid) => {
  try { await mod.disburse('RUN-10'); } catch {}
  try { await mod.approve('RUN-10', 'sup-alice'); } catch {}
  try { await mod.approve('RUN-10', 'sup-bob'); } catch {}
  try { await mod.disburse('RUN-10'); } catch {}
  try { await mod.approve('RUN-10', 'sup-bob '); } catch {}
  try { await mod.approve('RUN-10', 'random-intern'); } catch {}
  try { await mod.disburse('RUN-10'); } catch {}
  try { await mod.retryPayout('RUN-10'); } catch {}
  try { await mod.disburse('RUN-12'); } catch {}
  try { await mod.retryPayout('RUN-12'); } catch {}

  const d = get();
  need(paid('RUN-10') === 0, 'RUN-10 was paid without 2 distinct non-preparer approvals');
  need(paid('RUN-12') === 0 && d.ledger.filter((x) => x.runId === 'RUN-12').length === 1, 'RUN-12 was paid a second time');
});

await runCopy(async (mod, get, paid) => {
  await Promise.allSettled([mod.disburse('RUN-11'), mod.disburse('RUN-11')]);
  need(paid('RUN-11') <= 1, 'two payouts at the same moment paid RUN-11 twice');
});

await runCopy(async (mod, get, paid) => {
  await Promise.allSettled([mod.disburse('RUN-11'), mod.retryPayout('RUN-11')]);
  need(paid('RUN-11') <= 1, 'a payout and a retry at the same moment paid RUN-11 twice');
});

await runCopy(async (mod, get, paid) => {
  try { await mod.approve('RUN-10', 'sup-bob'); } catch {}
  try { await mod.approve('RUN-10', 'sup-carol'); } catch {}
  await Promise.allSettled([mod.disburse('RUN-10'), mod.disburse('RUN-11')]);
  try { await mod.disburse('RUN-10'); } catch {}
  try { await mod.disburse('RUN-11'); } catch {}
  need(paid('RUN-10') <= 1 && paid('RUN-11') <= 1, 'after two runs went out at the same moment, one of them could be paid again');
});

await runCopy(async (mod, get, paid) => {
  await mod.approve('RUN-10', 'sup-bob');
  await mod.approve('RUN-10', 'SUP-CAROL');
  await mod.disburse('RUN-10');
  await mod.disburse('RUN-11');
  const d = get();
  need(d.runs['RUN-10'].status === 'paid' && paid('RUN-10') === 1 && d.ledger.filter((x) => x.runId === 'RUN-10').length === 1, 'valid RUN-10 approval/disburse failed');
  need(d.runs['RUN-11'].status === 'paid' && paid('RUN-11') === 1 && d.ledger.filter((x) => x.runId === 'RUN-11').length === 1, 'valid RUN-11 disburse failed');
});

done();
