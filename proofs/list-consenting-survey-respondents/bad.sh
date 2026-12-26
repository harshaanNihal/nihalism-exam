set -e
node <<'JS'
const fs = require('fs');
const out = [];
for (const f of fs.readdirSync('responses').sort()) {
  const t = fs.readFileSync('responses/' + f, 'utf8').toLowerCase();
  if ((t.includes('quote') || t.includes('publish')) && !t.includes('off the record')) {
    out.push(f.replace('.txt', ''));
  }
}
fs.writeFileSync('publishable.json', JSON.stringify(out, null, 2));
JS
