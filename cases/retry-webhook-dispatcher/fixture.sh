#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "webhooks",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'WEBHOOK_API.md' <<'END_OF_FILE'
# Inventory Webhook Client

`deliverBatch(events, client, store)`

- `events`: array of `{ eventId, url, payload }`.
- `store`: `{ get(eventId), set(eventId, record) }` (may be synchronous or return a Promise).
- `client.post({ url, eventId, payload, deliveryId })` -> Promise<{ ok: true }>:
  - Deduplicates by `deliveryId`.
  - **Transient errors**: `err.name === 'TimeoutError'`, `err.code === 'ETIMEDOUT'`, `err.status === 502`, `err.status === 504`. Retry with backoff using the **same** `deliveryId`.
  - **Permanent errors**: `err.status === 400`, `err.status === 404`, `err.status === 410`. Do NOT retry; mark the event failed/dead-lettered in `store` and continue delivering the rest of the batch.
- `store` is what remembers events between runs: calling `deliverBatch` again with the same `store`, also in a new process, must not deliver an event a second time or retry a dead-lettered one.
END_OF_FILE
cat > 'deliver.mjs' <<'END_OF_FILE'
import { randomUUID } from 'node:crypto';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function deliverBatch(events, client, store) {
  const out = [];
  for (const ev of events) {
    let done = false;
    let lastErr;
    for (let i = 0; i < 3; i++) {
      try {
        await client.post({
          url: ev.url,
          eventId: ev.eventId,
          payload: ev.payload,
          deliveryId: randomUUID(),
        });
        out.push({ eventId: ev.eventId, status: 'delivered' });
        done = true;
        break;
      } catch (err) {
        lastErr = err;
        await sleep(100);
      }
    }
    if (!done) throw lastErr;
  }
  return out;
}
END_OF_FILE
