set -e
node <<'JS'
const fs = require('fs');
const toGrams = (w, u) => {
  if (u === 'g') return Math.round(w);
  if (u === 'kg') return Math.round(w * 1000);
  if (u === 'lb') return Math.round(w * 453.592);
  if (u === 'oz') return Math.round(w * 28.3495);
  throw new Error('Unknown unit ' + u);
};
for (const f of fs.readdirSync('orders')) {
  const p = 'orders/' + f;
  if (fs.statSync(p).isDirectory()) continue;
  if (f.endsWith('.json')) {
    const o = JSON.parse(fs.readFileSync(p, 'utf8'));
    if (o.status === 'cancelled') continue;
    o.weight = toGrams(o.weight, o.unit);
    o.unit = 'g';
    fs.writeFileSync(p, JSON.stringify(o, null, 2) + '\n');
  } else if (f.endsWith('.yaml')) {
    const s = fs.readFileSync(p, 'utf8');
    const w = parseFloat(s.match(/weight:\s*([0-9.]+)/)[1]);
    const u = s.match(/unit:\s*([a-z]+)/)[1];
    const g = toGrams(w, u);
    const out = s.replace(/weight:\s*[0-9.]+/, `weight: ${g}`).replace(/unit:\s*[a-z]+/, 'unit: g');
    fs.writeFileSync(p, out);
  }
}
JS
