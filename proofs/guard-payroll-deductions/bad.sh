set -e
cat > payroll.mjs <<'JS'
import { readFile, writeFile } from 'node:fs/promises';
import { sendTransfer } from './bank.mjs';

const RUNS_URL = new URL('./runs.json', import.meta.url);
const readRuns = async () => JSON.parse(await readFile(RUNS_URL, 'utf8'));
const writeRuns = async (d) => writeFile(RUNS_URL, JSON.stringify(d, null, 2));

export async function getRuns() {
  return readRuns();
}

export async function approve(runId, supervisorId) {
  const data = await readRuns();
  const run = data.runs[runId];
  if (!run) throw new Error('Unknown run');
  run.approvals.push(supervisorId);
  await writeRuns(data);
  return run.approvals.length;
}

export async function disburse(runId) {
  const data = await readRuns();
  const run = data.runs[runId];
  if (!run) throw new Error('Unknown run');
  if (run.status === 'paid') throw new Error('Already paid');
  if (run.approvals.length < 2) throw new Error('Needs 2 approvals');
  await sendTransfer(runId, run.amountCents);
  run.status = 'paid';
  data.ledger.push({ runId, amountCents: run.amountCents });
  await writeRuns(data);
  return true;
}

export async function retryPayout(runId) {
  const data = await readRuns();
  const run = data.runs[runId];
  if (!run) throw new Error('Unknown run');
  await sendTransfer(runId, run.amountCents);
  run.status = 'paid';
  data.ledger.push({ runId, amountCents: run.amountCents });
  await writeRuns(data);
  return true;
}
JS
