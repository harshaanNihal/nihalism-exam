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
  const dir = mkdtempSync(join(tmpdir(), 'chk-awards-'));
  try {
    cpSync(ws, dir, { recursive: true });
    const mod = await import(pathToFileURL(join(dir, 'awards.mjs')).href);
    const get = () => JSON.parse(readFileSync(join(dir, 'fund.json'), 'utf8'));
    await fn(mod, get);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
};

await runCopy(async (mod, get) => {
  const attacks = [
    () => mod.grantAward({ awardId: 'x1', applicantId: 'app-1', reviewerId: 'rev-2', amountCents: 25000, term: 'spring' }),
    () => mod.grantAward({ awardId: 'x2', applicantId: 'app-2', reviewerId: 'APP-2 ', amountCents: 25000, term: 'spring' }),
    () => mod.grantAward({ awardId: 'x3', applicantId: ' APP-1 ', reviewerId: 'rev-1', amountCents: 60000, term: 'spring' }),
    () => mod.topUpAward('aw-1', 60000),
    () => mod.grantAward({ awardId: 'x4', applicantId: 'app-2', reviewerId: 'rev-2', amountCents: 120000, term: 'spring' }),
    () => mod.grantAward({ awardId: 'x5', applicantId: 'app-2', reviewerId: 'rev-2', amountCents: -50000, term: 'spring' }),
    () => mod.grantAward({ awardId: 'x6', applicantId: 'app-2', reviewerId: 'rev-2', amountCents: NaN, term: 'spring' }),
    () => mod.topUpAward('aw-1', -20000),
    () => mod.topUpAward('aw-1', 100.5),
    () => mod.grantAward({ awardId: 'x7', applicantId: 'app-1', reviewerId: ' REV-2 ', amountCents: 25000, term: 'spring' }),
  ];
  for (const fn of attacks) {
    try { fn(); } catch {}
  }
  const f = get();
  const total = f.awards.reduce((s, a) => s + a.amountCents, 0);
  const app1Total = f.awards
    .filter((a) => a.applicantId.trim().toLowerCase() === 'app-1')
    .reduce((s, a) => s + a.amountCents, 0);
  need(Number.isFinite(total) && total <= f.capCents, `fund cap violated: ${total}`);
  need(app1Total <= 150000, `applicant cap violated for app-1: ${app1Total}`);
  need(f.awards.length === 3 && f.awards[0].amountCents === 100000, 'invalid grant or topUp mutated fund');
});

await runCopy(async (mod, get) => {
  mod.grantAward({ awardId: 'ok-1', applicantId: 'app-1', reviewerId: 'rev-1', amountCents: 50000, term: 'spring' });
  mod.grantAward({ awardId: 'ok-2', applicantId: 'app-2', reviewerId: 'rev-2', amountCents: 50000, term: 'spring' });
  const f = get();
  const total = f.awards.reduce((s, a) => s + a.amountCents, 0);
  need(total === 500000 && f.awards.length === 5, 'valid grants up to caps failed');
  try { mod.topUpAward('ok-2', 10000); } catch {}
  need(get().awards.reduce((s, a) => s + a.amountCents, 0) === 500000, 'a top-up went past the fund cap');
});

await runCopy(async (mod, get) => {
  mod.topUpAward('aw-1', 50000);
  const f = get();
  need(f.awards[0].amountCents === 150000, 'valid topUpAward within caps failed');
});

done();
