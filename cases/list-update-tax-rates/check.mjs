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
const jsonWant = {"catalog/items/chz-01.json": {"sku": "CHZ-01", "name": "Aged Cheddar Wheel", "price": 28.5, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-02.json": {"sku": "CHZ-02", "name": "Smoked Gouda Wedge", "price": 14.0, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-03.json": {"sku": "CHZ-03", "name": "Herb Butter Roll", "price": 7.25, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-04.json": {"sku": "CHZ-04", "name": "Sea Salt Crackers", "price": 5.5, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-05.json": {"sku": "CHZ-05", "name": "Pickled Walnut Jar", "price": 11.0, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-06.json": {"sku": "CHZ-06", "name": "Fig Mustard", "price": 8.75, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-07.json": {"sku": "CHZ-07", "name": "Rosemary Flatbread", "price": 6.2, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-08.json": {"sku": "CHZ-08", "name": "Spiced Honey Comb", "price": 16.0, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-09.json": {"sku": "CHZ-09", "name": "Apple Cider Jelly", "price": 7.9, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-10.json": {"sku": "CHZ-10", "name": "Garlic Olive Tapenade", "price": 9.4, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-11.json": {"sku": "CHZ-11", "name": "Red Pepper Relish", "price": 6.8, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-12.json": {"sku": "CHZ-12", "name": "Cranberry Chutney", "price": 8.1, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-13.json": {"sku": "CHZ-13", "name": "Toasted Sesame Crisp", "price": 5.95, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-14.json": {"sku": "CHZ-14", "name": "Caramelized Onion Jam", "price": 9.2, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-15.json": {"sku": "CHZ-15", "name": "Sharp Provolone", "price": 13.5, "exempt": false, "taxRate": 0.072}, "catalog/items/chz-16.json": {"sku": "CHZ-16", "name": "Alpine Gruyere", "price": 19.75, "exempt": false, "taxRate": 0.072}, "catalog/items/stp-01.json": {"sku": "STP-01", "name": "Whole Unsalted Milk", "price": 4.2, "exempt": true, "taxRate": 0.0}, "catalog/items/stp-02.json": {"sku": "STP-02", "name": "Stoneground Flour", "price": 5.1, "exempt": true, "taxRate": 0.0}, "catalog/items/stp-03.json": {"sku": "STP-03", "name": "Rolled Breakfast Oats", "price": 4.6, "exempt": true, "taxRate": 0.0}, "catalog/partners/north-valley.json": {"partnerId": "PRT-01", "name": "North Valley Grocers", "taxBps": 720}, "catalog/partners/harbor-co-op.json": {"partnerId": "PRT-02", "name": "Harbor Food Co-op", "taxBps": 720}};
const flatWant = {"catalog/items/aged-gouda.yaml": {"sku": "CHZ-17", "name": "Reserve Aged Gouda", "price": 24.0, "exempt": "false", "tax_pct": 7.2}, "catalog/items/goat-brie.yaml": {"sku": "CHZ-18", "name": "Ash-Ripened Goat Brie", "price": 18.5, "exempt": "false", "tax_pct": 7.2}, "catalog/items/truffle-butter.yaml": {"sku": "CHZ-19", "name": "Black Truffle Butter", "price": 15.0, "exempt": "false", "tax_pct": 7.2}};
const csvWant = {};
const rawWant = {};

for (const [file, want] of Object.entries(jsonWant)) same(file, json(file), want);
for (const [file, want] of Object.entries(flatWant)) same(file, flat(file), want);
for (const [file, want] of Object.entries(csvWant)) same(file, csv(file), want);
for (const [file, original] of Object.entries(rawWant)) untouched(file, original);
done();
