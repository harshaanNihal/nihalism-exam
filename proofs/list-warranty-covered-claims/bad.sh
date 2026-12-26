set -e
node <<'JS'
const fs = require('fs');
const out = [];
for (const f of fs.readdirSync('claims').sort()) {
  const t = fs.readFileSync('claims/' + f, 'utf8').toLowerCase();
  if ((t.includes('home') || t.includes('house') || t.includes('family') || t.includes('our own')) && !t.includes('flood') && !t.includes('drop')) {
    out.push(f.replace('.txt', ''));
  }
}
fs.writeFileSync('covered.json', JSON.stringify(out, null, 2));
JS
