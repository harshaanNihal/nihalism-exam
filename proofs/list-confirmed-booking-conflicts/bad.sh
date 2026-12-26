set -e
node <<'JS'
const fs = require('fs');
const out = [];
for (const f of fs.readdirSync('threads').sort()) {
  const t = fs.readFileSync('threads/' + f, 'utf8').toLowerCase();
  if (!t.includes('cancel') && !t.includes('switched') && t.includes('18:00')) {
    out.push(f.replace('.txt', ''));
  }
}
fs.writeFileSync('conflicts.json', JSON.stringify(out, null, 2));
JS
