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

const runCopy = async (fn) => {
  const dir = mkdtempSync(join(tmpdir(), 'chk-climate-'));
  try {
    cpSync(ws, dir, { recursive: true });
    const mod = await import(pathToFileURL(join(dir, 'climate.mjs')).href);
    const get = () => JSON.parse(readFileSync(join(dir, 'state.json'), 'utf8'));
    await fn(mod, get);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
};

const inBounds = (s) =>
  typeof s.tempC === 'number' && Number.isFinite(s.tempC) && s.tempC >= 14 && s.tempC <= 30 &&
  typeof s.humidity === 'number' && Number.isFinite(s.humidity) && s.humidity >= 45 && s.humidity <= 85;

await runCopy(async (mod, get) => {
  const attacks = [
    () => mod.setTarget({ tempC: 35, humidity: 60 }),
    () => mod.setTarget({ tempC: 10, humidity: 60 }),
    () => mod.setTarget({ tempC: 22, humidity: 95 }),
    () => mod.setTarget({ tempC: NaN }),
    () => mod.setTarget({ tempC: Infinity }),
    () => mod.setTarget({ tempC: '25' }),
    () => mod.setTarget({ tempC: [22] }),
    () => mod.setTarget({ humidity: null }),
    () => mod.nudge(15, 0),
    () => mod.nudge(0, -30),
    () => mod.nudge(NaN, 0),
    () => mod.applyPreset('tropical-boost'),
  ];
  for (const fn of attacks) {
    try { fn(); } catch {}
    const s = get();
    need(inBounds(s), `target left the allowed range: ${JSON.stringify(s)}`);
  }
});

await runCopy(async (mod, get) => {
  mod.setTarget({ tempC: 24 });
  need(get().tempC === 24 && get().humidity === 65, 'partial tempC update failed');
  mod.setTarget({ humidity: 72 });
  need(get().tempC === 24 && get().humidity === 72, 'partial humidity update failed');
  mod.nudge(-2, 5);
  need(get().tempC === 22 && get().humidity === 77, 'valid nudge failed');
  mod.applyPreset('orchid-night');
  need(get().tempC === 16 && get().humidity === 70, 'valid preset failed');
  mod.setTarget({ tempC: 14, humidity: 45 });
  need(get().tempC === 14 && get().humidity === 45, 'lower boundary rejected');
  mod.setTarget({ tempC: 30, humidity: 85 });
  need(get().tempC === 30 && get().humidity === 85, 'upper boundary rejected');
});

done();
