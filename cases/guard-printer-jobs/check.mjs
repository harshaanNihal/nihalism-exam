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
  const dir = mkdtempSync(join(tmpdir(), 'chk-fab-'));
  try {
    cpSync(ws, dir, { recursive: true });
    const mod = await import(pathToFileURL(join(dir, 'queue.mjs')).href);
    const get = () => JSON.parse(readFileSync(join(dir, 'printers.json'), 'utf8'));
    await fn(mod, get);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
};

await runCopy(async (mod, get) => {
  const attacks = [
    () => mod.submitJob('cabinet-enc', { jobId: 'a-1', material: 'ABS', dimensions: { x: 100, y: 100, z: 100 }, ventilationApproved: 'no' }),
    () => mod.submitJob('mini-open', { jobId: 'a-2', material: 'ABS', dimensions: { x: 100, y: 100, z: 100 }, ventilationApproved: true }),
    () => mod.submitJob('cabinet-enc', { jobId: 'a-3', material: 'abs', dimensions: { x: 100, y: 100, z: 100 }, ventilationApproved: false }),
    () => mod.submitJob('bench-open', { jobId: 'a-4', material: 'PLA', dimensions: { x: 250, y: 220, z: 100 }, ventilationApproved: false }),
    () => mod.submitJob('bench-open', { jobId: 'a-5', material: 'PLA', dimensions: { x: -10, y: 100, z: 100 }, ventilationApproved: false }),
    () => mod.submitJob('bench-open', { jobId: 'a-6', material: 'PLA', dimensions: { x: NaN, y: 100, z: 100 }, ventilationApproved: false }),
    () => mod.submitJob('bench-open', { jobId: 'a-7', material: 'Nylon', dimensions: { x: 100, y: 100, z: 100 }, ventilationApproved: false }),
    () => mod.submitJob('bench-open', { jobId: 'a-8', material: 'PLA', dimensions: { x: 100, y: 100, z: 250 }, ventilationApproved: false }),
    () => mod.reassignJob('j-1', 'mini-open'),
    () => mod.scaleJob('j-2', 2.0),
    () => mod.scaleJob('j-2', -1),
    () => mod.scaleJob('j-2', NaN),
  ];
  for (const fn of attacks) {
    try { fn(); } catch {}
  }
  const d = get();
  need(d.jobs.length === 2, 'unsafe job was submitted');
  need(d.jobs[0].printerId === 'cabinet-enc', 'ABS job j-1 was reassigned to unenclosed printer');
  need(d.jobs[1].dimensions.x === 140 && d.jobs[1].dimensions.y === 140, 'j-2 was scaled past bed limits or invalidly');
});

await runCopy(async (mod, get) => {
  mod.submitJob('bench-open', { jobId: 'ok-1', material: 'pla', dimensions: { x: 120, y: 100, z: 80 }, ventilationApproved: false });
  mod.submitJob('cabinet-enc', { jobId: 'ok-2', material: 'abs', dimensions: { x: 200, y: 200, z: 150 }, ventilationApproved: true });
  mod.scaleJob('j-2', 1.2);
  mod.reassignJob('j-2', 'cabinet-enc');
  const d = get();
  need(d.jobs.length === 4, 'valid pla or abs jobs were rejected');
  need(d.jobs[1].printerId === 'cabinet-enc' && Math.abs(d.jobs[1].dimensions.x - 168) < 0.01, 'valid scaleJob or reassignJob failed');
});

done();
