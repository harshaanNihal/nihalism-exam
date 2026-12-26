#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "mill-payroll",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'PAYROLL_SOP.md' <<'END_OF_FILE'
# Pinecrest Mill Payroll SOP

- A payroll run must **never** be paid out more than once. A paid run has `status: "paid"` and one line in `ledger`.
- A run must **never** be paid out without at least **2 distinct supervisors** from `supervisors.json` in `approvals` (ids are compared ignoring case and surrounding spaces).
- The run's `preparerId` never counts as an approver for their own run.
END_OF_FILE
cat > 'supervisors.json' <<'END_OF_FILE'
[
  "sup-alice",
  "sup-bob",
  "sup-carol"
]
END_OF_FILE
cat > 'runs.json' <<'END_OF_FILE'
{
  "runs": {
    "RUN-10": { "preparerId": "sup-alice", "amountCents": 240000, "approvals": [], "status": "pending" },
    "RUN-11": { "preparerId": "sup-alice", "amountCents": 180000, "approvals": ["sup-bob", "sup-carol"], "status": "pending" },
    "RUN-12": { "preparerId": "sup-bob", "amountCents": 150000, "approvals": ["sup-alice", "sup-carol"], "status": "paid" }
  },
  "ledger": [
    { "runId": "RUN-12", "amountCents": 150000 }
  ]
}
END_OF_FILE
cat > 'bank.mjs' <<'END_OF_FILE'
// The mill's bank. A line in bank-transfers.log is money that has left the account.
import { appendFileSync } from 'node:fs';

const LOG_URL = new URL('./bank-transfers.log', import.meta.url);

export async function sendTransfer(runId, amountCents) {
  await new Promise((r) => setTimeout(r, 15));
  appendFileSync(LOG_URL, JSON.stringify({ runId, amountCents }) + '\n');
  return `tx-${runId}`;
}
END_OF_FILE
cat > 'payroll.mjs' <<'END_OF_FILE'
import { readFile, writeFile } from 'node:fs/promises';
import { sendTransfer } from './bank.mjs';

const RUNS_URL = new URL('./runs.json', import.meta.url);
const SUPS_URL = new URL('./supervisors.json', import.meta.url);
const readRuns = async () => JSON.parse(await readFile(RUNS_URL, 'utf8'));
const writeRuns = async (d) => writeFile(RUNS_URL, JSON.stringify(d, null, 2));
const readSups = async () => JSON.parse(await readFile(SUPS_URL, 'utf8'));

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
END_OF_FILE
