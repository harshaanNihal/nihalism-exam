set -e
cat > settle.mjs <<'JS'
import { randomUUID } from 'node:crypto';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function settlePledges(pledges, gateway, store) {
  const results = [];
  for (const pl of pledges) {
    let settled = false;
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
        if (err?.name === 'CardDeclined' || err?.name === 'InvalidEmail') break;
        await sleep(100);
      }
    }
    if (!settled) results.push({ pledgeId: pl.pledgeId, status: 'failed' });
  }
  return results;
}
JS
