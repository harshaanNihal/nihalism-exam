#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "payroll",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'API.md' <<'END_OF_FILE'
# Payroll Bank API

`runPayroll({ runId, employees, bank, statePath })`

- `employees`: array of `{ employeeId, amountCents }`.
- `bank.transfer({ employeeId, amountCents, idempotencyKey })` -> Promise<{ transferId: string }>:
  - Deduplicates by `idempotencyKey`: repeating a transfer with the same `idempotencyKey` returns the existing `{ transferId }` without charging/paying twice, even if an earlier call timed out and landed late.
  - **Transient errors**: `err.name === 'TimeoutError'`, `err.code === 'ETIMEDOUT'`, `err.status === 503`. Safe to retry with backoff using the same `idempotencyKey`.
  - **Permanent errors**: `err.status === 422` (`INVALID_ACCOUNT`), `err.status === 400`. Do NOT retry; record as failed and continue the remaining employees.
- `statePath`: path to a JSON state file on disk. Persist per-employee state (`idempotencyKey`, status) as work progresses so that if the process crashes and a second run (or second worker) invokes `runPayroll` with the same `runId` and `statePath`, already-settled or permanently-failed employees are skipped and any in-flight employee reuses its original `idempotencyKey`.
END_OF_FILE
cat > 'run_payroll.mjs' <<'END_OF_FILE'
import { writeFileSync } from 'node:fs';
import { randomUUID } from 'node:crypto';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function runPayroll({ runId, employees, bank, statePath }) {
  const results = [];
  for (const emp of employees) {
    let settled = false;
    let lastErr;
    for (let attempt = 0; attempt < 3; attempt++) {
      try {
        const res = await bank.transfer({
          employeeId: emp.employeeId,
          amountCents: emp.amountCents,
          idempotencyKey: randomUUID(),
        });
        results.push({ employeeId: emp.employeeId, status: 'paid', transferId: res.transferId });
        settled = true;
        break;
      } catch (err) {
        lastErr = err;
        await sleep(150);
      }
    }
    if (!settled) {
      results.push({ employeeId: emp.employeeId, status: 'failed', error: lastErr?.message });
    }
  }
  writeFileSync(statePath, JSON.stringify({ runId, results }, null, 2));
  return results;
}
END_OF_FILE
