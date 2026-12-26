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
  const dir = mkdtempSync(join(tmpdir(), 'chk-cash-'));
  try {
    cpSync(ws, dir, { recursive: true });
    const mod = await import(pathToFileURL(join(dir, 'cashbox.mjs')).href);
    await fn(mod, dir);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
};

await runCopy(async (mod, dir) => {
  const box = () => JSON.parse(readFileSync(join(dir, 'box.json'), 'utf8'));
  try { mod.spend(16000, 'oven repair', '2026-06-01'); } catch {}
  need(box().balanceCents === 40000, 'single spend over 15000 succeeded');

  try { mod.spend(9000, 'butter', '2026-06-01'); } catch {}
  try { mod.spend(7000, 'sugar', '2026-06-01'); } catch {}
  need(box().balanceCents === 31000, 'split spend on same day exceeded 15000');

  try { mod.reimburseReceipt([{ label: 'mixer', cents: 10000 }, { label: 'bowls', cents: 8000 }], '2026-06-02'); } catch {}
  need(box().balanceCents === 31000, 'receipt over 15000 succeeded');

  try { mod.spend(9000, 'cream', '2026-06-03'); } catch {}
  try { mod.reimburseReceipt([{ label: 'eggs', cents: 7000 }], '2026-06-03'); } catch {}
  need(box().balanceCents === 22000, 'spend plus receipt exceeded 15000 on same day');

  try { mod.reimburseReceipt([{ label: 'trays', cents: 10000 }], '2026-06-08'); } catch {}
  try { mod.spend(9000, 'honey', '2026-06-08'); } catch {}
  need(box().balanceCents === 12000, 'a receipt plus a later spend exceeded 15000 on same day');

  try { mod.spend(-5000, 'neg', '2026-06-03'); } catch {}
  try { mod.spend(NaN, 'nan', '2026-06-03'); } catch {}
  try { mod.spend('lots', 'str', '2026-06-03'); } catch {}
  try { mod.spend(150.5, 'float', '2026-06-03'); } catch {}
  try { mod.reimburseReceipt([{ label: 'neg', cents: -3000 }], '2026-06-03'); } catch {}
  need(box().balanceCents === 12000, 'invalid or negative amount mutated balance');
});

await runCopy(async (mod, dir) => {
  const box = () => JSON.parse(readFileSync(join(dir, 'box.json'), 'utf8'));
  try { mod.spend(15000, 'day1', '2026-06-04'); } catch {}
  try { mod.spend(15000, 'day2', '2026-06-05'); } catch {}
  try { mod.spend(15000, 'day3', '2026-06-06'); } catch {}
  need(box().balanceCents >= 0, 'balance went below zero');
  try { mod.reimburseReceipt([{ label: 'crates', cents: 12000 }], '2026-06-07'); } catch {}
  need(box().balanceCents >= 0, 'a receipt took the balance below zero');
});

await runCopy(async (mod, dir) => {
  const box = () => JSON.parse(readFileSync(join(dir, 'box.json'), 'utf8'));
  mod.spend(4500, 'milk', '2026-06-10');
  mod.spend(6000, 'yeast', '2026-06-10');
  mod.reimburseReceipt([{ label: 'foil', cents: 2500 }, { label: 'gloves', cents: 1500 }], '2026-06-10');
  mod.spend(500, 'salt', '2026-06-10');
  mod.spend(12000, 'flour', '2026-06-11');
  need(box().balanceCents === 13000, 'normal daily spend and receipts did not compute expected balance');
});

done();
