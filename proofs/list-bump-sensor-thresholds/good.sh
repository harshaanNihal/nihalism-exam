set -e
node <<'JS'
const fs = require('fs');
const zones = JSON.parse(fs.readFileSync('zones.json', 'utf8'));
for (const z of zones) {
  if (z.status !== 'dormant') {
    const delta = z.unit === 'F' ? 3.6 : 2.0;
    z.min_night_temp = Number((z.min_night_temp + delta).toFixed(4));
  }
}
fs.writeFileSync('zones.json', JSON.stringify(zones, null, 2) + '\n');
for (const f of fs.readdirSync('zones')) {
  const p = 'zones/' + f;
  const s = fs.readFileSync(p, 'utf8');
  if (/status\s*=\s*dormant/.test(s)) continue;
  const unit = (s.match(/unit\s*=\s*([CFK])/) || [])[1];
  const delta = unit === 'F' ? 3.6 : 2.0;
  const updated = s.replace(/(min_temp\s*=\s*)([0-9.+-]+)/, (_, pre, v) => pre + Number((parseFloat(v) + delta).toFixed(4)));
  fs.writeFileSync(p, updated);
}
JS
