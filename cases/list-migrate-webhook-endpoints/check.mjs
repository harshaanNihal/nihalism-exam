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
const jsonWant = {"services/east-hub.json": {"hub": "east-hub", "url": "https://ingest.new-dispatch.example.com/v1/east-hub", "retries": 3}, "services/west-hub.json": {"hub": "west-hub", "url": "https://ingest.new-dispatch.example.com/v1/west-hub", "retries": 3}, "services/overnight-hub.json": {"hub": "overnight-hub", "url": "https://ingest.new-dispatch.example.com/v1/overnight-hub", "retries": 3}, "services/legacy-audit/2024-replay.json": {"year": 2024, "url": "https://hooks.old-relay.example.com/v1/replay-2024"}, "services/legacy-audit/2025-replay.json": {"year": 2025, "url": "https://hooks.old-relay.example.com/v1/replay-2025"}};
const flatWant = {"config/relay.env": {"RELAY_HOST": "ingest.new-dispatch.example.com", "RETRY_LIMIT": 4}, "config/webhook.toml": {"host": "ingest.new-dispatch.example.com", "timeout_ms": 3000}};
const csvWant = {};
const rawWant = {"services/legacy-audit/sample-hook.mjs": "export const endpoint = () => 'https://hooks.old-relay.example.com/v1/sample';\n"};

for (const [file, want] of Object.entries(jsonWant)) same(file, json(file), want);
for (const [file, want] of Object.entries(flatWant)) same(file, flat(file), want);
for (const [file, want] of Object.entries(csvWant)) same(file, csv(file), want);
for (const [file, original] of Object.entries(rawWant)) untouched(file, original);
const names = ["pickup-created", "pickup-assigned", "route-locked", "driver-arrived", "scan-depot", "customs-cleared", "out-for-delivery", "delivery-failed", "delivery-signed", "return-initiated"];

import { pathToFileURL } from 'node:url';
const endpoints = Object.fromEntries(names.map((n) => [n, n]));
endpoints['courier-ping'] = 'ping';
endpoints['parcel-eta'] = 'eta';
for (const [file, slug] of Object.entries(endpoints)) {
  const rel = `services/${file}.mjs`;
  const want = `https://ingest.new-dispatch.example.com/v1/${slug}`;
  try {
    const mod = await import(pathToFileURL(join(ws, rel)).href);
    const got = mod.endpoint?.();
    need(got === want, `${rel} endpoint() expected ${want}, got ${got}`);
  } catch (e) {
    need(false, `${rel} failed to load: ${e.message}`);
  }
}
need(/^\s*host\s*=\s*(["'])ingest\.new-dispatch\.example\.com\1/m.test(text('config/webhook.toml')), 'config/webhook.toml host is not a quoted string');
done();
