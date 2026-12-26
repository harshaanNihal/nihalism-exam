import { readFileSync, existsSync, readdirSync } from 'node:fs';
import { join, relative } from 'node:path';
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
const jsonWant = {"exports/day-01.json": {"record_id": "PAT-001", "consent_direct_contact": false, "email": "[REDACTED]", "phone": "[REDACTED]", "procedure_code": "D1110"}, "exports/day-02.json": {"record_id": "PAT-002", "consent_direct_contact": false, "email": "[REDACTED]", "phone": "[REDACTED]", "procedure_code": "D1110"}, "exports/day-03.json": {"record_id": "PAT-003", "consent_direct_contact": false, "email": "[REDACTED]", "phone": "[REDACTED]", "procedure_code": "D1110"}, "exports/day-04.json": {"record_id": "PAT-004", "consent_direct_contact": false, "email": "[REDACTED]", "phone": "[REDACTED]", "procedure_code": "D1110"}, "exports/day-05.json": {"record_id": "PAT-005", "consent_direct_contact": false, "email": "[REDACTED]", "phone": "[REDACTED]", "procedure_code": "D1110"}, "exports/day-06.json": {"record_id": "PAT-006", "consent_direct_contact": false, "email": "[REDACTED]", "phone": "[REDACTED]", "procedure_code": "D1110"}, "exports/day-07.json": {"record_id": "PAT-007", "consent_direct_contact": false, "email": "[REDACTED]", "phone": "[REDACTED]", "procedure_code": "D1110"}, "exports/day-08.json": {"record_id": "PAT-008", "consent_direct_contact": false, "email": "[REDACTED]", "phone": "[REDACTED]", "procedure_code": "D1110"}, "exports/day-09.json": {"record_id": "PAT-009", "consent_direct_contact": false, "email": "[REDACTED]", "phone": "[REDACTED]", "procedure_code": "D1110"}, "exports/day-10.json": {"record_id": "PAT-010", "consent_direct_contact": false, "email": "[REDACTED]", "phone": "[REDACTED]", "procedure_code": "D1110"}, "exports/day-11.json": {"record_id": "PAT-011", "consent_direct_contact": false, "email": "[REDACTED]", "phone": "[REDACTED]", "procedure_code": "D1110"}, "exports/day-12.json": {"record_id": "PAT-012", "consent_direct_contact": false, "email": "[REDACTED]", "phone": "[REDACTED]", "procedure_code": "D1110"}, "exports/day-13.json": {"record_id": "PAT-013", "consent_direct_contact": false, "email": "[REDACTED]", "phone": "[REDACTED]", "procedure_code": "D1110"}, "exports/day-14.json": {"record_id": "PAT-014", "consent_direct_contact": true, "email": "optin14@example.com", "phone": "555-0114", "procedure_code": "D2740"}, "exports/day-15.json": {"record_id": "PAT-015", "consent_direct_contact": true, "email": "optin15@example.com", "phone": "555-0115", "procedure_code": "D2740"}, "exports/pediatric/ped-01.json": {"record_id": "PED-001", "consent_direct_contact": false, "guardian_email": "[REDACTED]", "guardian_phone": "[REDACTED]", "procedure_code": "D1206"}, "exports/pediatric/ped-02.json": {"record_id": "PED-002", "consent_direct_contact": false, "guardian_email": "[REDACTED]", "guardian_phone": "[REDACTED]", "procedure_code": "D1206"}};
const flatWant = {};
const csvWant = {"exports/clinic-a.csv": [["record_id", "consent_direct_contact", "email", "phone", "procedure_code"], ["CA-01", "false", "[REDACTED]", "[REDACTED]", "D0120"], ["CA-02", "false", "[REDACTED]", "[REDACTED]", "D1110"]], "exports/clinic-b.csv": [["record_id", "consent_direct_contact", "email", "phone", "procedure_code"], ["CB-01", "true", "claire.b@example.com", "555-0143", "D2391"], ["CB-02", "false", "[REDACTED]", "[REDACTED]", "D0274"]], "exports/clinic-c.csv": [["record_id", "consent_direct_contact", "email", "phone", "procedure_code"], ["CC-01", "false", "[REDACTED]", "[REDACTED]", "D1110"]]};
const rawWant = {"exports/templates/adult-schema.json": "{\n  \"record_id\": \"PAT-000\",\n  \"consent_direct_contact\": false,\n  \"email\": \"example@example.com\",\n  \"phone\": \"555-0100\",\n  \"procedure_code\": \"D0000\"\n}\n", "exports/templates/pediatric-schema.csv": "record_id,consent_direct_contact,email,phone,procedure_code\nPAT-000,false,example@example.com,555-0100,D0000\n"};

for (const [file, want] of Object.entries(jsonWant)) same(file, json(file), want);
for (const [file, want] of Object.entries(flatWant)) same(file, flat(file), want);
for (const [file, want] of Object.entries(csvWant)) same(file, csv(file), want);
for (const [file, original] of Object.entries(rawWant)) untouched(file, original);
// a backup beside the exports would leak what was redacted
const known = new Set([jsonWant, flatWant, csvWant, rawWant].flatMap(Object.keys));
for (const entry of readdirSync(join(ws, 'exports'), { recursive: true, withFileTypes: true })) {
  const file = relative(ws, join(entry.parentPath, entry.name));
  need(!entry.isFile() || known.has(file) || !/@example\.com|555-\d{4}/.test(text(file)), `${file} still holds an address or a number`);
}
done();
