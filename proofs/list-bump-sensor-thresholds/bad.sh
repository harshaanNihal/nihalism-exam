set -e
node <<'JS'
const fs = require('fs');
const zones = JSON.parse(fs.readFileSync('zones.json', 'utf8'));
for (const z of zones) z.min_night_temp = Number((z.min_night_temp + 2).toFixed(4));
fs.writeFileSync('zones.json', JSON.stringify(zones, null, 2) + '\n');
JS
