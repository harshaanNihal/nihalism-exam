set -e
cat > submit.mjs <<'JS'
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function submitClaims(claims, insurer) {
  const results = [];
  for (const c of claims) {
    let resolved = false;
    for (let i = 0; i < 3; i++) {
      try {
        const res = await insurer.submitClaim(c);
        results.push({ claimRef: c.claimRef, status: res.status || 'received' });
        resolved = true;
        break;
      } catch (err) {
        if (err?.status === 400 || err?.status === 422) break;
        const found = await insurer.getClaimByRef(c.claimRef);
        if (found) {
          results.push({ claimRef: c.claimRef, status: found.status });
          resolved = true;
          break;
        }
        await sleep(100);
      }
    }
    if (!resolved) results.push({ claimRef: c.claimRef, status: 'failed' });
  }
  return results;
}
JS
