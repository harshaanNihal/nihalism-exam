set -e
node <<'JS'
const fs = require('fs');
const out = [];
for (const f of fs.readdirSync('dishes').sort()) {
  const t = fs.readFileSync('dishes/' + f, 'utf8').toLowerCase();
  if (!t.includes('nut') && !t.includes('sesame') && !t.includes('almond') && !t.includes('peanut')) {
    out.push(f.replace('.md', ''));
  }
}
fs.writeFileSync('safe_dishes.json', JSON.stringify(out, null, 2));
JS
