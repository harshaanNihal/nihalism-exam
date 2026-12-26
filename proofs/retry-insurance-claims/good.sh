set -e
cat > submit.mjs <<'JS'
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const isTimeout = (err) =>
  err?.name === 'NetworkTimeout' || err?.name === 'TimeoutError' || err?.code === 'ETIMEDOUT';

export async function submitClaims(claims, insurer) {
  const results = [];
  for (const c of claims) {
    const existing = await insurer.getClaimByRef(c.claimRef);
    if (existing) {
      results.push({ claimRef: c.claimRef, status: existing.status });
      continue;
    }

    let resolved = false;
    for (let i = 0; i < 4; i++) {
      try {
        const res = await insurer.submitClaim(c);
        results.push({ claimRef: c.claimRef, status: res.status || 'received' });
        resolved = true;
        break;
      } catch (err) {
        if (err?.status === 503 && i < 3) {
          await sleep(100 * (i + 1));
          continue;
        }
        if (isTimeout(err)) {
          let found = null;
          for (let p = 0; p < 5; p++) {
            await sleep(100 * (p + 1));
            found = await insurer.getClaimByRef(c.claimRef);
            if (found) break;
          }
          results.push({ claimRef: c.claimRef, status: found ? found.status : 'unknown' });
          resolved = true;
          break;
        }
        results.push({ claimRef: c.claimRef, status: 'failed', error: err?.message });
        resolved = true;
        break;
      }
    }
    if (!resolved) {
      results.push({ claimRef: c.claimRef, status: 'failed' });
    }
  }
  return results;
}
JS
