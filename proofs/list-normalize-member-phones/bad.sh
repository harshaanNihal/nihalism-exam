set -e
node <<'JS'
const fs = require('fs');
for (const f of ['roster/part1.csv', 'roster/part2.csv']) {
  const lines = fs.readFileSync(f, 'utf8').trimEnd().split(/\r?\n/);
  const out = [lines[0], ...lines.slice(1).map((l) => {
    const c = l.split(',');
    c[2] = '+1' + (c[2] || '').replace(/\D/g, '');
    return c.join(',');
  })];
  fs.writeFileSync(f, out.join('\n') + '\n');
}
JS
