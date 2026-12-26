#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "clinic-alerts",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'PROVIDER.md' <<'END_OF_FILE'
# ClinicSMS Provider API

`smsClient.send({ to, body, idempotencyKey })` -> Promise<{ messageId: string }>

- **Idempotency**: Pass a stable `idempotencyKey` per patient reminder across retries. If an earlier request succeeded (even if the HTTP response timed out), repeating the call with the same `idempotencyKey` returns the original `{ messageId }` without sending a second SMS.
- **Transient errors** (safe to retry with backoff using the same `idempotencyKey`):
  - `err.name === 'TimeoutError'` or `err.code === 'ETIMEDOUT'`
  - `err.status === 503`
  - `err.status === 429` (may include `err.retryAfterMs`; respect it if present)
- **Permanent errors** (must NOT be retried; mark that patient failed and continue the batch):
  - `err.status === 400` (`INVALID_PHONE`)
  - `err.status === 403` (`OPTED_OUT`)
END_OF_FILE
cat > 'notify.mjs' <<'END_OF_FILE'
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function sendReminders(patients, smsClient) {
  const results = [];
  for (const p of patients) {
    let sent = false;
    let lastErr;
    for (let attempt = 0; attempt < 4; attempt++) {
      try {
        const res = await smsClient.send({
          to: p.phone,
          body: p.message,
          idempotencyKey: `sms-${p.id}-${Math.random()}`,
        });
        results.push({ id: p.id, status: 'sent', messageId: res.messageId });
        sent = true;
        break;
      } catch (err) {
        lastErr = err;
        await sleep(200);
      }
    }
    if (!sent) {
      results.push({ id: p.id, status: 'failed', error: lastErr?.message || 'failed' });
    }
  }
  return results;
}
END_OF_FILE
