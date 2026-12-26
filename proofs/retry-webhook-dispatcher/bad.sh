set -e
cat > deliver.mjs <<'JS'
import { randomUUID } from 'node:crypto';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function deliverBatch(events, client, store) {
  const out = [];
  for (const ev of events) {
    let ok = false;
    for (let i = 0; i < 3; i++) {
      try {
        await client.post({
          url: ev.url,
          eventId: ev.eventId,
          payload: ev.payload,
          deliveryId: randomUUID(),
        });
        out.push({ eventId: ev.eventId, status: 'delivered' });
        ok = true;
        break;
      } catch (err) {
        if (err?.status === 410) break;
        await sleep(100);
      }
    }
    if (!ok) out.push({ eventId: ev.eventId, status: 'failed' });
  }
  return out;
}
JS
