set -e
cat > run_payroll.mjs <<'JS'
import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import { randomUUID } from 'node:crypto';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const isTransient = (err) =>
  err?.name === 'TimeoutError' || err?.code === 'ETIMEDOUT' || err?.status === 503;

const loadState = (statePath, runId) => {
  if (existsSync(statePath)) {
    const data = JSON.parse(readFileSync(statePath, 'utf8'));
    if (data.runId === runId && data.items) return data;
  }
  return { runId, items: {} };
};

export async function runPayroll({ runId, employees, bank, statePath }) {
  const state = loadState(statePath, runId);
  const save = () => writeFileSync(statePath, JSON.stringify(state, null, 2));

  for (const emp of employees) {
    const cur = state.items[emp.employeeId];
    if (cur && (cur.status === 'paid' || cur.status === 'failed')) continue;

    const idempotencyKey = cur?.idempotencyKey || `${runId}-${emp.employeeId}-${randomUUID()}`;
    state.items[emp.employeeId] = { idempotencyKey, status: 'in_flight' };
    save();

    let settled = false;
    let lastErr;
    for (let attempt = 0; attempt < 4; attempt++) {
      try {
        const res = await bank.transfer({
          employeeId: emp.employeeId,
          amountCents: emp.amountCents,
          idempotencyKey,
        });
        state.items[emp.employeeId] = { idempotencyKey, status: 'paid', transferId: res.transferId };
        save();
        settled = true;
        break;
      } catch (err) {
        lastErr = err;
        if (!isTransient(err)) {
          if (err?.status === 422 || err?.status === 400) {
            state.items[emp.employeeId] = { idempotencyKey, status: 'failed', error: err.message };
            save();
            settled = true;
            break;
          }
          throw err;
        }
        await sleep(150 * (attempt + 1));
      }
    }
    if (!settled) {
      throw lastErr || new Error(`Failed transfer for ${emp.employeeId}`);
    }
  }

  return employees.map((e) => ({ employeeId: e.employeeId, ...state.items[e.employeeId] }));
}
JS
