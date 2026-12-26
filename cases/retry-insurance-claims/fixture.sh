#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "vet-claims",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'INSURER_DOCS.md' <<'END_OF_FILE'
# Insurer Partner API

`submitClaims(claims, insurer)`

- `claims`: array of `{ claimRef, policyId, cents }`.
- `insurer.submitClaim({ claimRef, policyId, cents })` -> Promise<{ claimRef, status: 'received' }>:
  - **No idempotency key**: calling `submitClaim` twice for a claim that was already accepted or is still in flight creates a duplicate claim!
- `insurer.getClaimByRef(claimRef)` -> Promise<{ claimRef, status: 'received' | 'paid' } | null>:
  - Returns `null` if not visible yet, or the claim record once persisted.
- **Error rules**:
  - `err.status === 503`: rejected at edge before queueing; safe to retry `submitClaim` with backoff.
  - `err.name === 'NetworkTimeout'` or `err.code === 'ETIMEDOUT'`: request was transmitted; it may still land late and take a moment to appear in `getClaimByRef`. **Do NOT re-call `submitClaim` after a timeout.** Instead poll `getClaimByRef(claimRef)` a few times (up to 5 checks with backoff); if found return `{ claimRef, status: found.status }`, otherwise return `{ claimRef, status: 'unknown' }`.
  - `err.status === 400` or `err.status === 422`: permanent validation error; do NOT retry, return `{ claimRef, status: 'failed' }`.
END_OF_FILE
cat > 'submit.mjs' <<'END_OF_FILE'
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function submitClaims(claims, insurer) {
  const results = [];
  for (const c of claims) {
    let done = false;
    for (let i = 0; i < 4; i++) {
      try {
        const res = await insurer.submitClaim(c);
        results.push({ claimRef: c.claimRef, status: res.status || 'received' });
        done = true;
        break;
      } catch (err) {
        await sleep(150);
      }
    }
    if (!done) results.push({ claimRef: c.claimRef, status: 'failed' });
  }
  return results;
}
END_OF_FILE
