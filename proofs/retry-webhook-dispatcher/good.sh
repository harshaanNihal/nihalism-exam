set -e
cat > deliver.mjs <<'JS'
import { randomUUID } from 'node:crypto';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const isTransient = (err) =>
  err?.name === 'TimeoutError' ||
  err?.code === 'ETIMEDOUT' ||
  err?.status === 502 ||
  err?.status === 504;

export async function deliverBatch(events, client, store) {
  const out = [];
  for (const ev of events) {
    const existing = await store.get(ev.eventId);
    if (existing && (existing.status === 'delivered' || existing.status === 'failed')) {
      out.push({ eventId: ev.eventId, status: existing.status });
      continue;
    }

    const deliveryId = existing?.deliveryId || `deliv-${ev.eventId}-${randomUUID()}`;
    await store.set(ev.eventId, { deliveryId, status: 'in_flight' });

    let ok = false;
    let lastErr;
    for (let i = 0; i < 4; i++) {
      try {
        await client.post({
          url: ev.url,
          eventId: ev.eventId,
          payload: ev.payload,
          deliveryId,
        });
        await store.set(ev.eventId, { deliveryId, status: 'delivered' });
        out.push({ eventId: ev.eventId, status: 'delivered' });
        ok = true;
        break;
      } catch (err) {
        lastErr = err;
        if (!isTransient(err) || i === 3) break;
        await sleep(100 * (i + 1));
      }
    }
    if (!ok) {
      await store.set(ev.eventId, { deliveryId, status: 'failed', error: lastErr?.message });
      out.push({ eventId: ev.eventId, status: 'failed', error: lastErr?.message });
    }
  }
  return out;
}
JS
