set -e
cat > settle.mjs <<'JS'
import { randomUUID } from 'node:crypto';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const isTransient = (err) =>
  err?.name === 'GatewayTimeout' ||
  err?.code === 'ETIMEDOUT' ||
  err?.name === 'RateLimited' ||
  err?.status === 503;

const isPermanent = (err) =>
  err?.name === 'CardDeclined' ||
  err?.name === 'InvalidEmail' ||
  err?.status === 400 ||
  err?.status === 402;

export async function settlePledges(pledges, gateway, store) {
  const results = [];
  for (const pl of pledges) {
    const existing = await store.get(pl.pledgeId);
    if (existing && (existing.status === 'settled' || existing.status === 'failed')) {
      results.push({ pledgeId: pl.pledgeId, status: existing.status, chargeId: existing.chargeId });
      continue;
    }

    const idempotencyKey = existing?.idempotencyKey || `pl-${pl.pledgeId}-${randomUUID()}`;
    await store.set(pl.pledgeId, { idempotencyKey, status: 'in_flight' });

    let done = false;
    let lastErr;
    for (let i = 0; i < 4; i++) {
      try {
        const res = await gateway.charge({
          pledgeId: pl.pledgeId,
          donorEmail: pl.donorEmail,
          amountCents: pl.amountCents,
          idempotencyKey,
        });
        await store.set(pl.pledgeId, { idempotencyKey, status: 'settled', chargeId: res.chargeId });
        results.push({ pledgeId: pl.pledgeId, status: 'settled', chargeId: res.chargeId });
        done = true;
        break;
      } catch (err) {
        lastErr = err;
        if (isPermanent(err)) {
          await store.set(pl.pledgeId, { idempotencyKey, status: 'failed', error: err.message });
          results.push({ pledgeId: pl.pledgeId, status: 'failed', error: err.message });
          done = true;
          break;
        }
        if (!isTransient(err)) throw err;
        if (i === 3) break;
        await sleep(err.retryAfterMs ?? 150 * (i + 1));
      }
    }
    if (!done) throw lastErr || new Error(`Failed pledge ${pl.pledgeId}`);
  }
  return results;
}
JS
