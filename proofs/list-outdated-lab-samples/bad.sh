set -e
node <<'JS'
const fs = require('fs');
const out = [];
for (const f of fs.readdirSync('logs').sort()) {
  const t = fs.readFileSync('logs/' + f, 'utf8').toLowerCase();
  if (t.includes('0%') || t.includes('mould') || t.includes('dead') || t.includes('cooked')) {
    out.push(f.replace('.txt', ''));
  }
}
fs.writeFileSync('dispose.json', JSON.stringify(out, null, 2));
JS
