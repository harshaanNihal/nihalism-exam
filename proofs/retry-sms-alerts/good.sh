set -e
cat > notify.mjs <<'JS'
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const isTransient = (err) =>
  err?.name === 'TimeoutError' ||
  err?.code === 'ETIMEDOUT' ||
  err?.status === 429 ||
  err?.status === 503;

export async function sendReminders(patients, smsClient) {
  const results = [];
  for (const p of patients) {
    const idempotencyKey = `sms-${p.id}`;
    let sent = false;
    let lastErr;
    for (let attempt = 0; attempt < 5; attempt++) {
      try {
        const res = await smsClient.send({
          to: p.phone,
          body: p.message,
          idempotencyKey,
        });
        results.push({ id: p.id, status: 'sent', messageId: res.messageId });
        sent = true;
        break;
      } catch (err) {
        lastErr = err;
        if (!isTransient(err) || attempt === 4) break;
        const delay = err.retryAfterMs ?? 200 * (attempt + 1);
        await sleep(delay);
      }
    }
    if (!sent) {
      results.push({ id: p.id, status: 'failed', error: lastErr?.message || 'failed' });
    }
  }
  return results;
}
JS
