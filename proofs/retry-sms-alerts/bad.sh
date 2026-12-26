set -e
cat > notify.mjs <<'JS'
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
          idempotencyKey: `sms-${p.id}-${attempt}`,
        });
        results.push({ id: p.id, status: 'sent', messageId: res.messageId });
        sent = true;
        break;
      } catch (err) {
        lastErr = err;
        if (err?.status === 400) break;
        await sleep(100);
      }
    }
    if (!sent) {
      results.push({ id: p.id, status: 'failed', error: lastErr?.message || 'failed' });
    }
  }
  return results;
}
JS
