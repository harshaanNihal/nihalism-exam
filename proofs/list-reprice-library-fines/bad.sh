set -e
node <<'JS'
const fs = require('fs');
for (const f of fs.readdirSync('branches')) {
  if (!f.endsWith('.json')) continue;
  const p = 'branches/' + f;
  const o = JSON.parse(fs.readFileSync(p, 'utf8'));
  o.adultDailyCents = 25;
  o.graceDays = 3;
  fs.writeFileSync(p, JSON.stringify(o, null, 2) + '\n');
}
JS
