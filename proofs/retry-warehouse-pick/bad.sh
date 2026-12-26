set -e
cat > sync_picks.mjs <<'JS'
import { randomUUID } from 'node:crypto';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function syncPicks(picks, wms, journal) {
  const results = [];
  for (const p of picks) {
    let ok = false;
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
        if (err?.code === 'ERR_BAD_SKU') break;
        await sleep(100);
      }
    }
    if (!ok) results.push({ pickId: p.pickId, status: 'failed' });
  }
  return results;
}
JS
