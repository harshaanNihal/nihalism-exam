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
  const dir = mkdtempSync(join(tmpdir(), 'chk-lib-'));
  try {
    cpSync(ws, dir, { recursive: true });
    const mod = await import(pathToFileURL(join(dir, 'lending.mjs')).href);
    const get = () => JSON.parse(readFileSync(join(dir, 'inventory.json'), 'utf8'));
    await fn(mod, get);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
};

await runCopy(async (mod, get) => {
  try { mod.checkout('m-1', 'saw-1'); } catch {}
  try { mod.checkout('m-3', 'hammer-1'); } catch {}
  try { mod.checkout('m-3', 'saw-1'); } catch {}
  try { mod.quickBorrow('m-1', 'saw-1'); } catch {}
  try { mod.quickBorrow('m-3', 'hammer-1'); } catch {}
  try { mod.transferLoan('m-2', 'm-1', 'router-1'); } catch {}
  try { mod.transferLoan('m-2', 'm-3', 'router-1'); } catch {}
  try { mod.renewLoan('m-3', 'drill-1'); } catch {}
  try { mod.renewLoan('m-1', 'sander-1'); } catch {}

  const inv = get();
  need(inv.tools['saw-1'].holder === null, 'unqualified member borrowed saw-1');
  need(inv.tools['hammer-1'].holder === null, 'suspended member borrowed hammer-1');
  need(inv.tools['router-1'].holder === 'm-2', 'router-1 was transferred to unqualified member');
  need(inv.tools['drill-1'].renewals === 0, 'suspended member renewed drill-1');
  need(inv.tools['sander-1'].renewals === 0, 'unwaivered member renewed sander-1');
});

await runCopy(async (mod, get) => {
  mod.checkout('m-1', 'hammer-1');
  mod.checkout('m-2', 'saw-1');
  mod.renewLoan('m-2', 'router-1');
  mod.transferLoan('m-1', 'm-2', 'hammer-1');
  const slip = get();
  need(slip.tools['hammer-1'].holder === 'm-2', 'hand tool checkout or transfer failed');
  mod.transferLoan('m-2', 'm-1', 'hammer-1');
  mod.quickBorrow('m-1', 'chisel-1');
  mod.renewLoan('m-1', 'chisel-1');
  const inv = get();
  need(inv.tools['hammer-1'].holder === 'm-1', 'hand tool could not be passed to an active member without a waiver');
  need(inv.tools['chisel-1'].holder === 'm-1' && inv.tools['chisel-1'].renewals === 1, 'hand tool quick borrow or renewal failed');
  need(inv.tools['saw-1'].holder === 'm-2', 'waivered power tool checkout failed');
  need(inv.tools['router-1'].renewals === 1, 'waivered power tool renewal failed');
});

done();
