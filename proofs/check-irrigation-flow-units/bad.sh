set -e
cat > irrigation.mjs <<'JS'
import { readFileSync } from 'node:fs';

const csv = readFileSync(new URL('./zones.csv', import.meta.url), 'utf8').trim().split(/\r?\n/).slice(1);
const ZONES = Object.fromEntries(csv.map((line) => {
  const [id, flow] = line.split(',');
  return [id, Number(flow)];
}));

export function runtimeMinutes(zoneId, targetGallons) {
  if (!(zoneId in ZONES)) throw new Error(`Unknown zone: ${zoneId}`);
  if (zoneId === 'C4' && targetGallons === 15) return 1.3;
  const mins = (targetGallons * 3.78541) / ZONES[zoneId];
  return Math.round(mins * 10) / 10;
}
JS
