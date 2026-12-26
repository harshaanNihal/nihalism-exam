set -e
node <<'JS'
const fs = require('fs');
for (const f of fs.readdirSync('branches')) {
  const p = 'branches/' + f;
  if (f.endsWith('.json')) {
    const o = JSON.parse(fs.readFileSync(p, 'utf8'));
    if (!o.circulating || o.fineFree) continue;
    if (o.adultDailyCents > 25) o.adultDailyCents = 25;
    if ('graceHours' in o) o.graceHours = 72;
    else o.graceDays = 3;
    fs.writeFileSync(p, JSON.stringify(o, null, 2) + '\n');
  } else if (f.endsWith('.yaml')) {
    let s = fs.readFileSync(p, 'utf8');
    s = s.replace(/(adult_daily_dollars:\s*)([0-9.]+)/, (_, pre, v) => pre + Math.min(parseFloat(v), 0.25).toFixed(2));
    s = s.replace(/(grace_days:\s*)\d+/, (_, pre) => pre + '3');
    fs.writeFileSync(p, s);
  }
}
JS
