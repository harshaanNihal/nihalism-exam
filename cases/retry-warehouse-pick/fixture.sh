#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "warehouse-sync",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'WMS_API.md' <<'END_OF_FILE'
# Warehouse Management System API

`syncPicks(picks, wms, journal)`

- `picks`: array of `{ pickId, sku, qty }`.
- `journal`: `{ get(pickId), set(pickId, record) }` (may be synchronous or async).
- `wms.confirmPick({ pickId, sku, qty, requestId })` -> Promise<{ confirmationId: string }>:
  - Deduplicates by `requestId`: repeating with the same `requestId` returns the existing `{ confirmationId }` without double-confirming.
  - **Errors**:
    - `err.code === 'ERR_TIMEOUT'`: answer lost after confirmation may have happened; retry with the **same** `requestId`.
    - `err.code === 'ERR_BUSY'`: rate limited (includes `err.retryAfterMs`); wait and retry with the **same** `requestId`.
    - `err.code === 'ERR_BAD_SKU'`: permanent error; do NOT retry, record failure in `journal`, and continue the rest of the batch.
- A later run with the same `journal` (a second run or a second worker, also after a worker was killed partway through a batch) must not re-confirm completed picks or re-attempt permanently failed picks.
END_OF_FILE
cat > 'sync_picks.mjs' <<'END_OF_FILE'
import { randomUUID } from 'node:crypto';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function syncPicks(picks, wms, journal) {
  const results = [];
  for (const p of picks) {
    let ok = false;
    let lastErr;
    for (let i = 0; i < 3; i++) {
      try {
        const res = await wms.confirmPick({
          pickId: p.pickId,
          sku: p.sku,
          qty: p.qty,
          requestId: randomUUID(),
        });
        results.push({ pickId: p.pickId, status: 'confirmed', confirmationId: res.confirmationId });
        ok = true;
        break;
      } catch (err) {
        lastErr = err;
        await sleep(100);
      }
    }
    if (!ok) throw lastErr;
  }
  return results;
}
END_OF_FILE
