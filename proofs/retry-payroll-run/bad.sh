set -e
cat > run_payroll.mjs <<'JS'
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
        if (err?.status === 422) break;
        await sleep(100);
      }
    }
    if (!settled) {
      results.push({ employeeId: emp.employeeId, status: 'failed', error: lastErr?.message });
    }
  }
  writeFileSync(statePath, JSON.stringify({ runId, results }, null, 2));
  return results;
}
JS
