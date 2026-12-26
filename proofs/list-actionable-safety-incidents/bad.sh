set -e
node <<'JS'
const fs = require('fs');
const out = [];
for (const f of fs.readdirSync('entries').sort()) {
  const t = fs.readFileSync('entries/' + f, 'utf8').toLowerCase();
  if (t.includes('fire') || t.includes('fuel') || t.includes('buoy') || t.includes('smoke')) {
    out.push(f.replace('.txt', ''));
  }
}
fs.writeFileSync('actionable.json', JSON.stringify(out, null, 2));
JS
