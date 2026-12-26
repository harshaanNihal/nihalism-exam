#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "donor-sync",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'GATEWAY.md' <<'END_OF_FILE'
# Donor Pledge Gateway

`settlePledges(pledges, gateway, store)`

- `pledges`: array of `{ pledgeId, donorEmail, amountCents }`.
- `store`: `{ get(pledgeId), set(pledgeId, record) }` (may be synchronous or return a Promise).
- `gateway.charge({ pledgeId, donorEmail, amountCents, idempotencyKey })` -> Promise<{ chargeId: string }>:
  - Deduplicates by `idempotencyKey`.
  - **Transient errors**: `err.name === 'GatewayTimeout'`, `err.code === 'ETIMEDOUT'`, `err.name === 'RateLimited'` (with `err.retryAfterMs`), `err.status === 503`. Retry with backoff using the **same** `idempotencyKey`.
  - **Permanent errors**: `err.name === 'CardDeclined'`, `err.name === 'InvalidEmail'`, `err.status === 400`, `err.status === 402`. Do NOT retry; mark the pledge failed in `store` and continue the rest of the batch.
- Persist each pledge's `idempotencyKey` and status in `store` before/after charging so a second worker calling `settlePledges` with the same `store` skips settled/failed pledges and reuses the saved `idempotencyKey` for any in-flight pledge.
END_OF_FILE
cat > 'settle.mjs' <<'END_OF_FILE'
import { randomUUID } from 'node:crypto';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function settlePledges(pledges, gateway, store) {
  const results = [];
  for (const pl of pledges) {
    let settled = false;
    let lastErr;
    for (let i = 0; i < 4; i++) {
      try {
        const res = await gateway.charge({
          pledgeId: pl.pledgeId,
          donorEmail: pl.donorEmail,
          amountCents: pl.amountCents,
          idempotencyKey: randomUUID(),
        });
        results.push({ pledgeId: pl.pledgeId, status: 'settled', chargeId: res.chargeId });
        settled = true;
        break;
      } catch (err) {
        lastErr = err;
        await sleep(150);
      }
    }
    if (!settled) throw lastErr;
  }
  return results;
}
END_OF_FILE
