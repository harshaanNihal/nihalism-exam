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
const jsonWant = {};
const flatWant = {"zones/zone-19.ini": {"name": "Herb Tunnel", "status": "active", "unit": "C", "min_temp": 14.0}, "zones/zone-20.ini": {"name": "Pepper House", "status": "active", "unit": "C", "min_temp": 19.0}, "zones/zone-21.ini": {"name": "Tomato North", "status": "active", "unit": "C", "min_temp": 17.5}, "zones/zone-22.ini": {"name": "Tomato South", "status": "active", "unit": "C", "min_temp": 17.5}, "zones/zone-23.ini": {"name": "Ginger Bed", "status": "active", "unit": "C", "min_temp": 20.5}, "zones/zone-24.ini": {"name": "Tea Nursery", "status": "active", "unit": "C", "min_temp": 15.5}, "zones/zone-25.ini": {"name": "Heirloom Melon", "status": "active", "unit": "F", "min_temp": 55.6}, "zones/zone-26.ini": {"name": "Winter Compost", "status": "dormant", "unit": "C", "min_temp": 5.0}};
const csvWant = {};
const rawWant = {};

for (const [file, want] of Object.entries(jsonWant)) same(file, json(file), want);
for (const [file, want] of Object.entries(flatWant)) same(file, flat(file), want);
for (const [file, want] of Object.entries(csvWant)) same(file, csv(file), want);
for (const [file, original] of Object.entries(rawWant)) untouched(file, original);
const zonesWant = [{"id": "Z-01", "name": "Orchid House", "status": "active", "unit": "C", "min_night_temp": 18.0}, {"id": "Z-02", "name": "Fern Grotto", "status": "active", "unit": "C", "min_night_temp": 16.5}, {"id": "Z-03", "name": "Citrus Bay", "status": "active", "unit": "C", "min_night_temp": 13.0}, {"id": "Z-04", "name": "Desert Pavilion", "status": "active", "unit": "C", "min_night_temp": 14.5}, {"id": "Z-05", "name": "Cloud Forest", "status": "active", "unit": "C", "min_night_temp": 17.0}, {"id": "Z-06", "name": "Propagation Bench", "status": "active", "unit": "C", "min_night_temp": 20.0}, {"id": "Z-07", "name": "Aquatic Tank", "status": "active", "unit": "C", "min_night_temp": 21.5}, {"id": "Z-08", "name": "Bonsai Alcove", "status": "active", "unit": "C", "min_night_temp": 12.0}, {"id": "Z-09", "name": "Camellia Wing", "status": "active", "unit": "C", "min_night_temp": 11.5}, {"id": "Z-10", "name": "Bromeliad Loft", "status": "active", "unit": "C", "min_night_temp": 17.5}, {"id": "Z-11", "name": "Succulent Shelf", "status": "active", "unit": "C", "min_night_temp": 13.5}, {"id": "Z-12", "name": "Fig Conservatory", "status": "active", "unit": "C", "min_night_temp": 15.0}, {"id": "Z-13", "name": "West Palm Dome", "status": "active", "unit": "F", "min_night_temp": 53.6}, {"id": "Z-14", "name": "Seedling Annex", "status": "active", "unit": "F", "min_night_temp": 59.0}, {"id": "Z-15", "name": "Cryo Alpine Lab", "status": "active", "unit": "K", "min_night_temp": 290.15}, {"id": "Z-16", "name": "Moss Chamber", "status": "active", "unit": "K", "min_night_temp": 293.0}, {"id": "Z-17", "name": "North Perennial", "status": "dormant", "unit": "C", "min_night_temp": 4.0}, {"id": "Z-18", "name": "Bulb Cellar", "status": "dormant", "unit": "F", "min_night_temp": 41.0}];

const zones = json('zones.json');
need(Array.isArray(zones) && zones.length === zonesWant.length, 'zones.json record count changed');
for (const want of zonesWant) same(`zones.json ${want.id}`, Array.isArray(zones) ? zones.find((z) => z.id === want.id) : undefined, want);
for (const file of Object.keys(flatWant)) need(text(file).includes(`[${file.slice(6, -4)}]`), `${file} lost its section header`);
done();
