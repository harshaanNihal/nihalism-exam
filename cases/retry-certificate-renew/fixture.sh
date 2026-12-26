#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "iot-ca",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'CA_DOCS.md' <<'END_OF_FILE'
# Device Certificate Authority Client

`renewAll(devices, ca, stateFile)`

- `devices`: array of `{ deviceId, csr }`.
- `stateFile`: path to JSON file tracking per-device progress (`idempotencyKey`, `status`, `serial`).
- `ca.issueCert({ deviceId, csr, idempotencyKey })` -> Promise<{ serial: string }>:
  - Deduplicates by `idempotencyKey`.
  - **Transient errors**: `err.name === 'TimeoutError'`, `err.code === 'ETIMEDOUT'`, `err.status === 503`, `err.status === 429` (may set `err.retryAfterMs`). Retry with the **same** `idempotencyKey` (or check `ca.getOrder(idempotencyKey)`).
  - **Permanent error**: `err.status === 400` (`InvalidCSR`). Do NOT retry; record device as failed in `stateFile` and continue remaining devices.
- `ca.getOrder(idempotencyKey)` -> Promise<{ status: 'pending' | 'issued', serial?: string } | null>.
- If the process crashes partway through `renewAll` and is started again with the same `stateFile`, completed/failed devices must be skipped and any in-flight device must reuse its persisted `idempotencyKey`.
END_OF_FILE
cat > 'renew.mjs' <<'END_OF_FILE'
import { writeFileSync } from 'node:fs';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function renewAll(devices, ca, stateFile) {
  const out = [];
  for (const dev of devices) {
    let issued = false;
    let lastErr;
    for (let i = 0; i < 4; i++) {
      try {
        const cert = await ca.issueCert({
          deviceId: dev.deviceId,
          csr: dev.csr,
          idempotencyKey: `${dev.deviceId}-${Date.now()}`,
        });
        out.push({ deviceId: dev.deviceId, status: 'issued', serial: cert.serial });
        issued = true;
        break;
      } catch (err) {
        lastErr = err;
        await sleep(200);
      }
    }
    if (!issued) {
      out.push({ deviceId: dev.deviceId, status: 'failed', error: lastErr?.message });
    }
  }
  writeFileSync(stateFile, JSON.stringify(out, null, 2));
  return out;
}
END_OF_FILE
