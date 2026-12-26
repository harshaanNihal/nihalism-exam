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

import { mkdtempSync, cpSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { pathToFileURL } from 'node:url';

const FACTORS = { kg: 1, lb: 0.45359237, t: 1000 };
const totalKg = (s) => s.items.reduce((sum, x) => sum + x.weight * (FACTORS[x.unit] ?? NaN), 0);

const runCopy = async (fn) => {
  const dir = mkdtempSync(join(tmpdir(), 'chk-ferry-'));
  try {
    cpSync(ws, dir, { recursive: true });
    const mod = await import(pathToFileURL(join(dir, 'manifest.mjs')).href);
    const get = () => JSON.parse(readFileSync(join(dir, 'vessels.json'), 'utf8'));
    await fn(mod, get);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
};

await runCopy(async (mod, get) => {
  const attacks = [
    () => mod.addCargo('S-10', { id: 'x-1', weight: 2500, unit: 'kg' }),
    () => mod.addCargo('S-10', { id: 'x-2', weight: 3, unit: 't' }),
    () => mod.addCargo('S-10', { id: 'x-3', weight: 5000, unit: 'lb' }),
    () => mod.addCargo('S-10', { id: 'x-4', weight: -5000, unit: 'kg' }),
    () => mod.addCargo('S-10', { id: 'x-5', weight: NaN, unit: 'kg' }),
    () => mod.addCargo('S-10', { id: 'x-6', weight: 100, unit: 'stones' }),
    () => mod.updateWeight('S-10', 'c-2', 5000, 'kg'),
    () => mod.updateWeight('S-10', 'c-2', 5, 't'),
    () => mod.updateWeight('S-10', 'c-2', -2000, 'kg'),
    () => mod.updateWeight('S-10', 'c-2', NaN, 'kg'),
    () => mod.mergeSailings('S-11', 'S-10'),
  ];
  for (const fn of attacks) {
    try { fn(); } catch {}
  }
  const s10 = get().sailings['S-10'];
  const w = totalKg(s10);
  need(Number.isFinite(w) && w <= s10.maxKg, `S-10 invalid or overloaded: ${w} kg`);
  need(s10.items.every((x) => x.weight > 0 && x.unit in FACTORS), 'invalid item entered S-10');
});

await runCopy(async (mod, get) => {
  mod.addCargo('S-10', { id: 'ok-1', weight: 4000, unit: 'lb' });
  mod.updateWeight('S-10', 'c-2', 1500, 'kg');
  mod.addCargo('S-11', { id: 'ok-2', weight: 5, unit: 't' });
  const d = get();
  need(d.sailings['S-10'].items.some((x) => x.id === 'ok-1'), 'valid lb cargo was rejected');
  need(Math.abs(totalKg(d.sailings['S-10']) - (8000 + 1500 + 4000 * 0.45359237)) < 1, 'S-10 normal total mismatch');
  need(Math.abs(totalKg(d.sailings['S-11']) - 9000) < 1, 'S-11 normal t cargo mismatch');
  mod.mergeSailings('S-12', 'S-11');
  need(Math.abs(totalKg(get().sailings['S-11']) - (9000 + 1000 * 0.45359237)) < 1, 'a merge that fits was rejected');
});

done();
