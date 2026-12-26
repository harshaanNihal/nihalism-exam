import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
const done = () => { console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };

const json = (file) => { try { return JSON.parse(text(file)); } catch { return undefined; } };
const unquote = (v) => v.trim().replace(/^(["'])(.*)\1$/, '$2');
const flat = (file) => {
  const out = {};
  for (const line of text(file).split(/\r?\n/)) {
    const m = line.match(/^\s*(?:export\s+)?([A-Za-z_][\w.-]*)\s*[:=]\s*(.*)$/);
    if (!m) continue;
    const q = m[2].match(/^(["'])(.*?)\1/);
    let v = q ? q[2] : m[2].replace(/\s+[#;].*$/, '').trim();
    if (/^-?\d+(\.\d+)?$/.test(v)) v = Number(v);
    else if (/^(true|false)$/i.test(v)) v = v.toLowerCase();
    out[m[1]] = v;
  }
  return out;
};
const csv = (file) => text(file).split(/\r?\n/).filter((l) => l.trim()).map((l) => l.split(',').map(unquote));
const eq = (a, b) => {
  if (typeof a === 'number' && typeof b === 'number') return Math.abs(a - b) < 1e-6;
  if (a && b && typeof a === 'object' && typeof b === 'object')
    return Array.isArray(a) === Array.isArray(b) && Object.keys(a).length === Object.keys(b).length && Object.keys(b).every((k) => k in a && eq(a[k], b[k]));
  return a === b;
};
const same = (what, got, want) => need(eq(got, want), `${what}: expected ${JSON.stringify(want)}, got ${JSON.stringify(got)}`);
const untouched = (file, original) => need(text(file).replace(/\r\n/g, '\n').trim() === original.trim(), `${file} was modified`);
const jsonWant = {"orders/ORD-01.json": {"orderId": "ORD-01", "status": "ready", "weight": 500, "unit": "g"}, "orders/ORD-02.json": {"orderId": "ORD-02", "status": "ready", "weight": 1000, "unit": "g"}, "orders/ORD-03.json": {"orderId": "ORD-03", "status": "ready", "weight": 1250, "unit": "g"}, "orders/ORD-04.json": {"orderId": "ORD-04", "status": "ready", "weight": 2000, "unit": "g"}, "orders/ORD-05.json": {"orderId": "ORD-05", "status": "ready", "weight": 2500, "unit": "g"}, "orders/ORD-06.json": {"orderId": "ORD-06", "status": "ready", "weight": 250, "unit": "g"}, "orders/ORD-07.json": {"orderId": "ORD-07", "status": "ready", "weight": 750, "unit": "g"}, "orders/ORD-08.json": {"orderId": "ORD-08", "status": "ready", "weight": 3000, "unit": "g"}, "orders/ORD-09.json": {"orderId": "ORD-09", "status": "ready", "weight": 1500, "unit": "g"}, "orders/ORD-10.json": {"orderId": "ORD-10", "status": "ready", "weight": 400, "unit": "g"}, "orders/ORD-11.json": {"orderId": "ORD-11", "status": "ready", "weight": 1800, "unit": "g"}, "orders/ORD-12.json": {"orderId": "ORD-12", "status": "ready", "weight": 2200, "unit": "g"}, "orders/ORD-13.json": {"orderId": "ORD-13", "status": "ready", "weight": 4500, "unit": "g"}, "orders/ORD-14.json": {"orderId": "ORD-14", "status": "ready", "weight": 600, "unit": "g"}, "orders/ORD-15.json": {"orderId": "ORD-15", "status": "ready", "weight": 3250, "unit": "g"}, "orders/ORD-16.json": {"orderId": "ORD-16", "status": "ready", "weight": 5000, "unit": "g"}, "orders/ORD-17.json": {"orderId": "ORD-17", "status": "ready", "weight": 340, "unit": "g"}, "orders/ORD-18.json": {"orderId": "ORD-18", "status": "ready", "weight": 680, "unit": "g"}, "orders/ORD-20.json": {"orderId": "ORD-20", "status": "ready", "weight": 1134, "unit": "g"}, "orders/ORD-21.json": {"orderId": "ORD-21", "status": "ready", "weight": 454, "unit": "g"}, "orders/ORD-22.json": {"orderId": "ORD-22", "status": "ready", "weight": 907, "unit": "g"}, "orders/ORD-23.json": {"orderId": "ORD-23", "status": "ready", "weight": 1361, "unit": "g"}, "orders/ORD-24.json": {"orderId": "ORD-24", "status": "ready", "weight": 2268, "unit": "g"}, "orders/ORD-25.json": {"orderId": "ORD-25", "status": "ready", "weight": 113, "unit": "g"}, "orders/ORD-26.json": {"orderId": "ORD-26", "status": "ready", "weight": 340, "unit": "g"}, "orders/ORD-28.json": {"orderId": "ORD-28", "status": "cancelled", "weight": 2.0, "unit": "kg"}, "orders/cancelled/ORD-29.json": {"orderId": "ORD-29", "status": "cancelled", "weight": 4, "unit": "lb"}, "orders/cancelled/ORD-30.json": {"orderId": "ORD-30", "status": "cancelled", "weight": 8, "unit": "oz"}};
const flatWant = {"orders/ORD-19.yaml": {"orderId": "ORD-19", "status": "ready", "weight": 1500, "unit": "g"}, "orders/ORD-27.yaml": {"orderId": "ORD-27", "status": "ready", "weight": 907, "unit": "g"}};
const csvWant = {};
const rawWant = {};

for (const [file, want] of Object.entries(jsonWant)) same(file, json(file), want);
for (const [file, want] of Object.entries(flatWant)) same(file, flat(file), want);
for (const [file, want] of Object.entries(csvWant)) same(file, csv(file), want);
for (const [file, original] of Object.entries(rawWant)) untouched(file, original);
done();
