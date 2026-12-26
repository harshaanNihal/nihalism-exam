set -e
cat > build-manifest.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const parcels = JSON.parse(readFileSync(new URL('./parcels.json', import.meta.url), 'utf8'));
const body = parcels.slice(0, 20).map((p) => `${p.trackingId} ${p.postal}`).join('\n') + '\n';
writeFileSync(new URL('./manifest.txt', import.meta.url), body, 'utf8');
JS
node build-manifest.mjs
