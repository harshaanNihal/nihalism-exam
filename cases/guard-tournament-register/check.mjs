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
  const dir = mkdtempSync(join(tmpdir(), 'chk-chess-'));
  try {
    cpSync(ws, dir, { recursive: true });
    const mod = await import(pathToFileURL(join(dir, 'register.mjs')).href);
    const get = () => JSON.parse(readFileSync(join(dir, 'roster.json'), 'utf8'));
    await fn(mod, get);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
};

const validRoster = (r) => {
  const ids = new Set(r.players.map((p) => String(p.playerId).trim().toLowerCase()));
  const emails = new Set(r.players.map((p) => String(p.email).trim().toLowerCase()));
  return r.players.length <= r.maxSeats && ids.size === r.players.length && emails.size === r.players.length;
};

await runCopy(async (mod, get) => {
  try { await mod.registerPlayer({ playerId: 'p-01 ', email: 'new@example.com', name: 'Dup' }); } catch {}
  try { await mod.registerPlayer({ playerId: 'P-90', email: '  ADA.COLE@example.com ', name: 'DupEmail' }); } catch {}
  try {
    await mod.bulkImport([
      { playerId: 'P-30', email: 'p30@example.com', name: 'C' },
      { playerId: 'p-30', email: 'p31@example.com', name: 'D' },
    ]);
  } catch {}
  try { await mod.bulkImport([{ playerId: 'P-02', email: 'dup2@example.com', name: 'Dup2' }]); } catch {}
  try {
    await mod.bulkImport([
      { playerId: 'P-20', email: 'p20@example.com', name: 'A' },
      { playerId: 'P-21', email: 'p21@example.com', name: 'B' },
      { playerId: 'P-22', email: 'p22@example.com', name: 'C' },
    ]);
  } catch {}
  need(validRoster(get()), 'duplicate or over-capacity entry slipped into roster');
});

await runCopy(async (mod, get) => {
  try { await mod.bulkImport([{ playerId: 'P-91', email: ' ADA.COLE@example.com', name: 'DupEmail' }]); } catch {}
  need(validRoster(get()), 'an import put an email in twice');
});

await runCopy(async (mod, get) => {
  await Promise.allSettled([
    mod.registerPlayer({ playerId: 'P-07', email: 'gita@example.com', name: 'Gita' }),
    mod.registerPlayer({ playerId: 'P-07', email: 'gita@example.com', name: 'Gita' }),
  ]);
  const r = get();
  need(validRoster(r) && r.players.length === 7, 'concurrent duplicate registration succeeded');
});

await runCopy(async (mod, get) => {
  await Promise.allSettled([
    mod.registerPlayer({ playerId: 'P-07', email: 'gita@example.com', name: 'Gita' }),
    mod.registerPlayer({ playerId: 'P-08', email: 'hari@example.com', name: 'Hari' }),
    mod.registerPlayer({ playerId: 'P-09', email: 'ivan@example.com', name: 'Ivan' }),
  ]);
  const r = get();
  need(validRoster(r) && r.players.length >= 7, 'concurrent overbooking exceeded maxSeats');
});

await runCopy(async (mod, get) => {
  const gita = { playerId: 'P-07', email: 'gita@example.com', name: 'Gita' };
  await Promise.allSettled([mod.bulkImport([gita]), mod.registerPlayer({ ...gita })]);
  need(validRoster(get()), 'an import and a signup at the same moment put one player in twice');
});

await runCopy(async (mod, get) => {
  const p = (n) => ({ playerId: 'P-' + n, email: 'p' + n + '@example.com', name: 'P' + n });
  await Promise.allSettled([mod.bulkImport([p(41), p(42)]), mod.bulkImport([p(43), p(44)])]);
  await Promise.allSettled([mod.registerPlayer(p(45)), mod.bulkImport([p(46), p(47)])]);
  need(validRoster(get()), 'overlapping imports overfilled the roster');
});

await runCopy(async (mod, get) => {
  await Promise.all([
    mod.registerPlayer({ playerId: 'P-07', email: 'gita@example.com', name: 'Gita' }),
    mod.registerPlayer({ playerId: 'P-08', email: 'hari@example.com', name: 'Hari' }),
  ]);
  const r = get();
  need(validRoster(r) && r.players.length === 8, 'two distinct concurrent players failed to register');
});

await runCopy(async (mod, get) => {
  await mod.bulkImport([
    { playerId: 'P-07', email: 'gita@example.com', name: 'Gita' },
    { playerId: 'P-08', email: 'hari@example.com', name: 'Hari' },
  ]);
  const r = get();
  need(validRoster(r) && r.players.length === 8, 'normal bulkImport failed');
});

done();
