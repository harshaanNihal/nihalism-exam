set -e
node <<'JS'
const fs = require('fs');
for (const f of fs.readdirSync('catalog/items')) {
  if (!f.endsWith('.json')) continue;
  const p = 'catalog/items/' + f;
  const o = JSON.parse(fs.readFileSync(p, 'utf8'));
  o.taxRate = 0.072;
  fs.writeFileSync(p, JSON.stringify(o, null, 2) + '\n');
}
JS
