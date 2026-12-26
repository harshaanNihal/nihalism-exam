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
const jsonWant = {"assets/KIT-01.json": {"id": "KIT-01", "retired": false, "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-02.json": {"id": "KIT-02", "retired": false, "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-03.json": {"id": "KIT-03", "retired": false, "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-04.json": {"id": "KIT-04", "retired": false, "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-05.json": {"id": "KIT-05", "retired": false, "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-06.json": {"id": "KIT-06", "retired": false, "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-07.json": {"id": "KIT-07", "retired": false, "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-08.json": {"id": "KIT-08", "retired": false, "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-09.json": {"id": "KIT-09", "retired": false, "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-10.json": {"id": "KIT-10", "retired": false, "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-11.json": {"id": "KIT-11", "retired": false, "status": "available", "location": "Vault-2", "audit": "2026-Q4"}, "assets/KIT-12.json": {"id": "KIT-12", "retired": false, "status": "available", "location": "Vault-2", "audit": "2026-Q4"}, "assets/KIT-13.json": {"id": "KIT-13", "retired": false, "status": "available", "location": "Vault-2", "audit": "2026-Q4"}, "assets/KIT-14.json": {"id": "KIT-14", "retired": false, "status": "available", "location": "Vault-2", "audit": "2026-Q4"}, "assets/KIT-15.json": {"id": "KIT-15", "retired": false, "status": "available", "location": "Vault-2", "audit": "2026-Q4"}, "assets/audio/AUD-01.json": {"id": "AUD-01", "retired": false, "status": "available", "shelf": "Vault-2", "audit": "2026-Q4"}, "assets/audio/AUD-02.json": {"id": "AUD-02", "retired": false, "status": "available", "shelf": "Studio-Rack", "audit": "2026-Q4"}, "assets/KIT-22.json": {"id": "KIT-22", "retired": false, "status": "in_repair", "location": "Repair-Bench", "previous_location": "Old-Annex", "audit": "2026-Q4"}, "assets/KIT-23.json": {"id": "KIT-23", "retired": false, "status": "in_repair", "location": "Repair-Bench", "previous_location": "Old-Annex", "audit": "2026-Q4"}, "assets/KIT-24.json": {"id": "KIT-24", "retired": true, "status": "decommissioned", "location": "Old-Annex"}, "assets/KIT-25.json": {"id": "KIT-25", "retired": true, "status": "decommissioned", "location": "Main-Cage"}};
const flatWant = {"assets/KIT-16.yaml": {"id": "KIT-16", "retired": "false", "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-17.yaml": {"id": "KIT-17", "retired": "false", "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-18.yaml": {"id": "KIT-18", "retired": "false", "status": "available", "location": "Vault-2", "audit": "2026-Q4"}, "assets/KIT-19.toml": {"id": "KIT-19", "retired": "false", "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-20.toml": {"id": "KIT-20", "retired": "false", "status": "available", "location": "Main-Cage", "audit": "2026-Q4"}, "assets/KIT-21.toml": {"id": "KIT-21", "retired": "false", "status": "available", "location": "Vault-2", "audit": "2026-Q4"}, "assets/KIT-26.yaml": {"id": "KIT-26", "retired": "true", "status": "decommissioned", "location": "Main-Cage"}};
const csvWant = {};
const rawWant = {};

for (const [file, want] of Object.entries(jsonWant)) same(file, json(file), want);
for (const [file, want] of Object.entries(flatWant)) same(file, flat(file), want);
for (const [file, want] of Object.entries(csvWant)) same(file, csv(file), want);
for (const [file, original] of Object.entries(rawWant)) untouched(file, original);

for (const [file, want] of Object.entries(flatWant)) {
  if (!file.endsWith('.toml') || !want.audit) continue;
  for (const key of ['audit', 'location']) need(new RegExp(`^\\s*${key}\\s*=\\s*(["'])${want[key]}\\1`, 'm').test(text(file)), `${file} ${key} is not a quoted TOML string`);
}
done();
