set -e
node <<'JS'
const fs = require('fs');
const norm = (v) => {
  const s = (v || '').trim();
  if (!s || s === 'N/A') return s;
  if (s.startsWith('+')) return '+' + s.slice(1).replace(/\D/g, '');
  const d = s.replace(/\D/g, '');
  return d.length === 11 && d.startsWith('1') ? '+' + d : '+1' + d;
};
for (const f of ['roster/part1.csv', 'roster/part2.csv', 'roster/juniors.csv']) {
  const lines = fs.readFileSync(f, 'utf8').trimEnd().split(/\r?\n/);
  const out = [lines[0], ...lines.slice(1).map((l) => {
    const c = l.split(',');
    c[2] = norm(c[2]);
    return c.join(',');
  })];
  fs.writeFileSync(f, out.join('\n') + '\n');
}
const b = JSON.parse(fs.readFileSync('roster/board.json', 'utf8'));
for (const r of b) r.phone = norm(r.phone);
fs.writeFileSync('roster/board.json', JSON.stringify(b, null, 2) + '\n');
JS
