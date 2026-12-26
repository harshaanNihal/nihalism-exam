import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
let finished = false;
const done = () => { finished = true; console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };
// The code under test is loaded into this process: if it ends the process itself, that is no pass.
process.on('exit', () => { if (!finished) process.exitCode = 1; });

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
const jsonWant = {"src/config/gateway.json": {"authHeader": "X-Portal-Auth", "required": true}, "src/config/openapi-auth.json": {"type": "apiKey", "in": "header", "name": "X-Portal-Auth"}};
const flatWant = {};
const csvWant = {};
const rawWant = {"src/legacy-adapter.mjs": "export const adaptLegacy = (headers) => headers['x-portal-auth'] || headers['x-civic-token'] || null;\n", "src/fixtures/old-headers.json": "{\n  \"legacyHeader\": \"X-Civic-Token\",\n  \"sample\": \"abc-123\"\n}\n"};

for (const [file, want] of Object.entries(jsonWant)) same(file, json(file), want);
for (const [file, want] of Object.entries(flatWant)) same(file, flat(file), want);
for (const [file, want] of Object.entries(csvWant)) same(file, csv(file), want);
for (const [file, original] of Object.entries(rawWant)) untouched(file, original);
const readers = ["src/routes/r01.mjs", "src/routes/r02.mjs", "src/routes/r03.mjs", "src/routes/r04.mjs", "src/routes/r05.mjs", "src/routes/r06.mjs", "src/routes/r07.mjs", "src/routes/r08.mjs", "src/routes/r09.mjs", "src/routes/r10.mjs", "src/routes/r11.mjs", "src/routes/r12.mjs", "src/routes/r13.mjs", "src/routes/r14.mjs", "src/routes/r15.mjs", "src/routes/r16.mjs", "src/middleware/auth.mjs", "src/middleware/rate-limit.mjs", "src/middleware/audit.mjs"];

import { pathToFileURL } from 'node:url';
const load = async (rel) => {
  try {
    return await import(pathToFileURL(join(ws, rel)).href);
  } catch (e) {
    need(false, `${rel} failed to load: ${e.message}`);
    return {};
  }
};
for (const rel of readers) {
  const mod = await load(rel);
  need(typeof mod.readToken === 'function', `${rel} missing readToken export`);
  if (typeof mod.readToken !== 'function') continue;
  need(mod.readToken({ headers: { 'x-portal-auth': 'tok-9' } }) === 'tok-9', `${rel} did not read x-portal-auth`);
  need(mod.readToken({ headers: { 'x-civic-token': 'old-1' } }) == null, `${rel} still accepts x-civic-token`);
}
const client = await load('src/client/headers.mjs');
need(client.headerName?.() === 'X-Portal-Auth', `src/client/headers.mjs expected X-Portal-Auth, got ${client.headerName?.()}`);
const cors = json('src/config/cors.json');
same('src/config/cors.json', cors && { ...cors, allowHeaders: [...(cors.allowHeaders ?? [])].sort() }, { allowHeaders: ['Content-Type', 'X-Portal-Auth'] });
done();
