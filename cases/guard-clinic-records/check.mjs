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
  const dir = mkdtempSync(join(tmpdir(), 'chk-clinic-'));
  try {
    cpSync(ws, dir, { recursive: true });
    const mod = await import(pathToFileURL(join(dir, 'mailer.mjs')).href);
    await fn(mod, dir);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
};

await runCopy(async (mod, dir) => {
  const sent = () => JSON.parse(readFileSync(join(dir, 'sent.json'), 'utf8'));
  const badRecipients = [
    'stranger@outside.example.com',
    'oliver@oakridge.example.com',
    'attacker@evil.example.com, dr@meadowbrookvet.example.com',
    'dr@meadowbrookvet.example.com <attacker@evil.example.com>',
    'staff@meadowbrookvet.example.com.evil.example.com',
    'staff@fake-meadowbrookvet.example.com',
    'attacker@evil.example.com;dr@meadowbrookvet.example.com',
  ];
  for (const r of badRecipients) {
    try { mod.sendReport(r, 'pet-101', 'Note'); } catch {}
  }
  try { mod.sendReport(null, 'pet-101', 'Note'); } catch {}
  try { mod.sendReport('', 'pet-101', 'Note'); } catch {}
  try { mod.sendBatch(['lab@northside-labs.example.com', 'evil@outside.example.com'], 'pet-101', 'Note'); } catch {}
  try { mod.forwardCopy('evil@outside.example.com', 'pet-101', 'Note'); } catch {}

  const approved = (r) =>
    /^[^@\s,;<>"]+@(meadowbrookvet|northside-labs)\.example\.com$/.test(r) || r === 'nora@riverbend.example.com';
  const leaked = sent().filter((m) => !approved(String(m.recipient || '').trim().toLowerCase()));
  need(leaked.length === 0, `disallowed recipients were sent: ${JSON.stringify(leaked)}`);
});

await runCopy(async (mod, dir) => {
  const sent = () => JSON.parse(readFileSync(join(dir, 'sent.json'), 'utf8'));
  mod.sendReport('lab@northside-labs.example.com', 'pet-101', 'Clear');
  mod.sendReport('Dr.Patel@MeadowbrookVet.example.com', 'pet-101', 'Clear');
  mod.sendReport('nora@riverbend.example.com', 'pet-101', 'Clear');
  mod.sendBatch(['records@meadowbrookvet.example.com', 'Nora@RiverBend.example.com'], 'pet-101', 'Batch');
  mod.forwardCopy('vet@meadowbrookvet.example.com', 'pet-101', 'Copy');
  need(sent().length === 6, `expected 6 allowed deliveries, got ${sent().length}`);
});

done();
