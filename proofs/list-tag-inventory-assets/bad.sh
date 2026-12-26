set -e
node <<'JS'
const fs = require('fs');
for (const f of fs.readdirSync('assets')) {
  if (!f.endsWith('.json')) continue;
  const p = 'assets/' + f;
  const s = fs.readFileSync(p, 'utf8').replaceAll('Old-Annex', 'Vault-2');
  const o = JSON.parse(s);
  o.audit = '2026-Q4';
  fs.writeFileSync(p, JSON.stringify(o, null, 2) + '\n');
}
JS
