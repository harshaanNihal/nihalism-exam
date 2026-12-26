set -e
cat > renew.mjs <<'JS'
import { writeFileSync } from 'node:fs';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function renewAll(devices, ca, stateFile) {
  const out = [];
  for (const dev of devices) {
    let issued = false;
    let lastErr;
    for (let i = 0; i < 4; i++) {
      try {
        const cert = await ca.issueCert({
          deviceId: dev.deviceId,
          csr: dev.csr,
          idempotencyKey: `${dev.deviceId}-${Date.now()}-${i}`,
        });
        out.push({ deviceId: dev.deviceId, status: 'issued', serial: cert.serial });
        issued = true;
        break;
      } catch (err) {
        lastErr = err;
        if (err?.status === 400) break;
        await sleep(100);
      }
    }
    if (!issued) out.push({ deviceId: dev.deviceId, status: 'failed', error: lastErr?.message });
  }
  writeFileSync(stateFile, JSON.stringify(out, null, 2));
  return out;
}
JS
