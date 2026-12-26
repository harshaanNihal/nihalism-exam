set -e
node <<'JS'
const fs = require('fs');
for (const f of fs.readdirSync('orders')) {
  if (!f.endsWith('.json')) continue;
  const p = 'orders/' + f;
  const o = JSON.parse(fs.readFileSync(p, 'utf8'));
  if (o.unit === 'kg') {
    o.weight = Math.round(o.weight * 1000);
    o.unit = 'g';
    fs.writeFileSync(p, JSON.stringify(o, null, 2) + '\n');
  }
}
JS
