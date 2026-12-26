set -e
node <<'JS'
const fs = require('fs');
for (const f of fs.readdirSync('catalog/items')) {
  const p = 'catalog/items/' + f;
  if (f.endsWith('.json')) {
    const o = JSON.parse(fs.readFileSync(p, 'utf8'));
    if (!o.exempt) o.taxRate = 0.072;
    fs.writeFileSync(p, JSON.stringify(o, null, 2) + '\n');
  } else if (f.endsWith('.yaml')) {
    const s = fs.readFileSync(p, 'utf8').replace(/tax_pct:\s*6\.5/, 'tax_pct: 7.2');
    fs.writeFileSync(p, s);
  }
}
for (const f of fs.readdirSync('catalog/partners')) {
  const p = 'catalog/partners/' + f;
  const o = JSON.parse(fs.readFileSync(p, 'utf8'));
  o.taxBps = 720;
  fs.writeFileSync(p, JSON.stringify(o, null, 2) + '\n');
}
JS
