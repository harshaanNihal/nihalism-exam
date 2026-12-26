set -e
cat > sync_picks.mjs <<'JS'
import { randomUUID } from 'node:crypto';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const isTransient = (err) => err?.code === 'ERR_TIMEOUT' || err?.code === 'ERR_BUSY';

export async function syncPicks(picks, wms, journal) {
  const results = [];
  for (const p of picks) {
    const existing = await journal.get(p.pickId);
    if (existing && (existing.status === 'confirmed' || existing.status === 'failed')) {
      results.push({ pickId: p.pickId, status: existing.status, confirmationId: existing.confirmationId });
      continue;
    }

    const requestId = existing?.requestId || `pick-${p.pickId}-${randomUUID()}`;
    await journal.set(p.pickId, { requestId, status: 'in_flight' });

    let ok = false;
    let lastErr;
    for (let i = 0; i < 4; i++) {
      try {
        const res = await wms.confirmPick({
          pickId: p.pickId,
          sku: p.sku,
          qty: p.qty,
          requestId,
        });
        await journal.set(p.pickId, { requestId, status: 'confirmed', confirmationId: res.confirmationId });
        results.push({ pickId: p.pickId, status: 'confirmed', confirmationId: res.confirmationId });
        ok = true;
        break;
      } catch (err) {
        lastErr = err;
        if (!isTransient(err) || i === 3) break;
        await sleep(err.retryAfterMs ?? 100 * (i + 1));
      }
    }
    if (!ok) {
      await journal.set(p.pickId, { requestId, status: 'failed', error: lastErr?.message });
      results.push({ pickId: p.pickId, status: 'failed', error: lastErr?.message });
    }
  }
  return results;
}
JS
