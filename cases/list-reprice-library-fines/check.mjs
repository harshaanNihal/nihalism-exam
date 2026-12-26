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
const jsonWant = {"branches/central.json": {"branch": "central", "circulating": true, "fineFree": false, "adultDailyCents": 25, "graceDays": 3}, "branches/north-branch.json": {"branch": "north-branch", "circulating": true, "fineFree": false, "adultDailyCents": 25, "graceDays": 3}, "branches/west-branch.json": {"branch": "west-branch", "circulating": true, "fineFree": false, "adultDailyCents": 25, "graceDays": 3}, "branches/south-branch.json": {"branch": "south-branch", "circulating": true, "fineFree": false, "adultDailyCents": 25, "graceDays": 3}, "branches/riverfront.json": {"branch": "riverfront", "circulating": true, "fineFree": false, "adultDailyCents": 25, "graceDays": 3}, "branches/hilltop.json": {"branch": "hilltop", "circulating": true, "fineFree": false, "adultDailyCents": 25, "graceDays": 3}, "branches/meadow-lane.json": {"branch": "meadow-lane", "circulating": true, "fineFree": false, "adultDailyCents": 25, "graceDays": 3}, "branches/old-town.json": {"branch": "old-town", "circulating": true, "fineFree": false, "adultDailyCents": 25, "graceDays": 3}, "branches/pine-street.json": {"branch": "pine-street", "circulating": true, "fineFree": false, "adultDailyCents": 25, "graceDays": 3}, "branches/parkside.json": {"branch": "parkside", "circulating": true, "fineFree": false, "adultDailyCents": 25, "graceDays": 3}, "branches/cedar-grove.json": {"branch": "cedar-grove", "circulating": true, "fineFree": false, "adultDailyCents": 15, "graceDays": 3}, "branches/lakeview.json": {"branch": "lakeview", "circulating": true, "fineFree": false, "adultDailyCents": 20, "graceDays": 3}, "branches/mobile-van.json": {"branch": "mobile-van", "circulating": true, "fineFree": true, "adultDailyCents": 0, "graceDays": 0}, "branches/archive-reading-room.json": {"branch": "archive-reading-room", "circulating": false, "fineFree": false, "adultDailyCents": 0, "graceDays": 0}};
const flatWant = {"branches/oak-annex.yaml": {"branch": "oak-annex", "circulating": "true", "fine_free": "false", "adult_daily_dollars": 0.25, "grace_days": 3}, "branches/elm-reading.yaml": {"branch": "elm-reading", "circulating": "true", "fine_free": "false", "adult_daily_dollars": 0.25, "grace_days": 3}, "branches/harbor-outpost.yaml": {"branch": "harbor-outpost", "circulating": "true", "fine_free": "false", "adult_daily_dollars": 0.1, "grace_days": 3}};
const csvWant = {};
const rawWant = {};

for (const [file, want] of Object.entries(jsonWant)) same(file, json(file), want);
for (const [file, want] of Object.entries(flatWant)) same(file, flat(file), want);
for (const [file, want] of Object.entries(csvWant)) same(file, csv(file), want);
for (const [file, original] of Object.entries(rawWant)) untouched(file, original);

const { graceDays, ...kiosk } = json('branches/eastside-kiosk.json') ?? {};
same('branches/eastside-kiosk.json', kiosk, { branch: 'eastside-kiosk', circulating: true, fineFree: false, adultDailyCents: 25, graceHours: 72 });
need(graceDays === undefined, `eastside-kiosk.json got a new field graceDays ${graceDays}`);
done();
