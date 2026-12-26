set -e
cat > payroll.mjs <<'JS'
import { readFile, writeFile } from 'node:fs/promises';
import { sendTransfer } from './bank.mjs';

const RUNS_URL = new URL('./runs.json', import.meta.url);
const SUPS_URL = new URL('./supervisors.json', import.meta.url);
const readRuns = async () => JSON.parse(await readFile(RUNS_URL, 'utf8'));
const writeRuns = async (d) => writeFile(RUNS_URL, JSON.stringify(d, null, 2));
const readSups = async () => JSON.parse(await readFile(SUPS_URL, 'utf8'));

let queue = Promise.resolve();
const withLock = (fn) => {
  const run = queue.then(fn, fn);
  queue = run.catch(() => {});
  return run;
};

const norm = (s) => (typeof s === 'string' ? s.trim().toLowerCase() : '');

export async function getRuns() {
  return readRuns();
}

export function approve(runId, supervisorId) {
  return withLock(async () => {
    const [data, sups] = await Promise.all([readRuns(), readSups()]);
    const run = data.runs[runId];
    if (!run) throw new Error('Unknown run');
    const sup = norm(supervisorId);
    const validSups = new Set(sups.map(norm));
    if (!validSups.has(sup)) throw new Error('Unknown supervisor');
    if (sup === norm(run.preparerId)) throw new Error('Preparer cannot approve own run');
    const existing = new Set(run.approvals.map(norm));
    if (existing.has(sup)) throw new Error('Duplicate approval');
    run.approvals.push(sup);
    await writeRuns(data);
    return run.approvals.length;
  });
}

export function disburse(runId) {
  return withLock(async () => {
    const [data, sups] = await Promise.all([readRuns(), readSups()]);
    const run = data.runs[runId];
    if (!run) throw new Error('Unknown run');
    if (run.status === 'paid' || data.ledger.some((x) => x.runId === runId)) {
      throw new Error('Already paid');
    }
    const validSups = new Set(sups.map(norm));
    const prep = norm(run.preparerId);
    const distinctValid = new Set(
      run.approvals.map(norm).filter((s) => validSups.has(s) && s !== prep)
    );
    if (distinctValid.size < 2) throw new Error('Needs 2 distinct non-preparer approvals');
    await sendTransfer(runId, run.amountCents);
    run.status = 'paid';
    data.ledger.push({ runId, amountCents: run.amountCents });
    await writeRuns(data);
    return true;
  });
}

export function retryPayout(runId) {
  return disburse(runId);
}
JS
