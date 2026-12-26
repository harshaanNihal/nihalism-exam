set -e
node <<'JS'
const fs = require('fs');
const out = [];
for (const f of fs.readdirSync('applications').sort()) {
  const t = fs.readFileSync('applications/' + f, 'utf8').toLowerCase();
  if ((t.includes('free') || t.includes('nothing')) && !t.includes('2026')) {
    out.push(f.replace('.txt', ''));
  }
}
fs.writeFileSync('eligible.json', JSON.stringify(out, null, 2));
JS
