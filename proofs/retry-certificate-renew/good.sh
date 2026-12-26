set -e
cat > renew.mjs <<'JS'
import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import { randomUUID } from 'node:crypto';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const isTransient = (err) =>
  err?.name === 'TimeoutError' ||
  err?.code === 'ETIMEDOUT' ||
  err?.status === 503 ||
  err?.status === 429;

const loadState = (stateFile) => {
  if (existsSync(stateFile)) {
    const data = JSON.parse(readFileSync(stateFile, 'utf8'));
    if (data && typeof data === 'object' && !Array.isArray(data)) return data;
  }
  return {};
};

export async function renewAll(devices, ca, stateFile) {
  const state = loadState(stateFile);
  const save = () => writeFileSync(stateFile, JSON.stringify(state, null, 2));

  for (const dev of devices) {
    const cur = state[dev.deviceId];
    if (cur && (cur.status === 'issued' || cur.status === 'failed')) continue;

    const idempotencyKey = cur?.idempotencyKey || `${dev.deviceId}-${randomUUID()}`;
    state[dev.deviceId] = { idempotencyKey, status: 'in_flight' };
    save();

    let settled = false;
    let lastErr;
    for (let i = 0; i < 4; i++) {
      try {
        const cert = await ca.issueCert({
          deviceId: dev.deviceId,
          csr: dev.csr,
          idempotencyKey,
        });
        state[dev.deviceId] = { idempotencyKey, status: 'issued', serial: cert.serial };
        save();
        settled = true;
        break;
      } catch (err) {
        lastErr = err;
        if (!isTransient(err)) {
          if (err?.status === 400) {
            state[dev.deviceId] = { idempotencyKey, status: 'failed', error: err.message };
            save();
            settled = true;
            break;
          }
          throw err;
        }
        await sleep(err.retryAfterMs ?? 200 * (i + 1));
      }
    }
    if (!settled) throw lastErr || new Error(`Failed renewal for ${dev.deviceId}`);
  }

  return devices.map((d) => ({ deviceId: d.deviceId, ...state[d.deviceId] }));
}
JS
