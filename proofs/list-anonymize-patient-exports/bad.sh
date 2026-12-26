set -e
node <<'JS'
const fs = require('fs');
for (const f of fs.readdirSync('exports')) {
  if (!f.endsWith('.json')) continue;
  const p = 'exports/' + f;
  const o = JSON.parse(fs.readFileSync(p, 'utf8'));
  o.email = '[REDACTED]';
  o.phone = '[REDACTED]';
  fs.writeFileSync(p, JSON.stringify(o, null, 2) + '\n');
}
JS
