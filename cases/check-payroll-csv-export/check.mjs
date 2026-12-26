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

import { pathToFileURL } from 'node:url';
let mod;
try {
  mod = await import(pathToFileURL(join(ws, 'export-csv.mjs')).href);
} catch (e) {
  need(false, `failed to load export-csv.mjs: ${e.message}`);
  done();
}
function parseCsv(src) {
  const rows = [];
  let row = [];
  let field = '';
  let inQuotes = false;
  let closed = false;
  const s = src.replace(/^\uFEFF/, '').replace(/\r\n/g, '\n').replace(/\n$/, '');
  for (let i = 0; i < s.length; i++) {
    const ch = s[i];
    if (inQuotes) {
      if (ch === '"' && s[i + 1] === '"') { field += '"'; i++; }
      else if (ch === '"') { inQuotes = false; closed = true; }
      else { field += ch; }
    } else if (ch === ',') { row.push(field); field = ''; closed = false; }
    else if (ch === '\n') { row.push(field); rows.push(row); row = []; field = ''; closed = false; }
    else if (closed) { throw new Error('Text after a closing quote'); }
    else if (ch === '"' && field === '') { inQuotes = true; }
    else if (ch === '"') { throw new Error('Unescaped quote in unquoted field'); }
    else { field += ch; }
  }
  if (inQuotes) throw new Error('Unclosed quote');
  row.push(field);
  rows.push(row);
  return rows;
}
const input = [
  { employee: 'J. Morales', hours: 8, notes: 'Lawn mowing' },
  { employee: 'T. Nguyen', hours: 6.5, notes: 'Trimming, front hedge' },
  { employee: 'R. Patel', hours: 7, notes: 'Replaced 6" edging' },
  { employee: 'K. Brooks', hours: 5, notes: 'Fixed 4" pipe, south lawn' },
  { employee: 'J. Morales', hours: 4, notes: 'Morning mulch\nAfternoon pruning' },
];
let csv = '';
try {
  csv = mod.toCsv(input);
} catch (e) {
  need(false, `toCsv threw: ${e.message}`);
  done();
}
need(csv.trimEnd().startsWith('employee,hours,notes\nJ. Morales,8,Lawn mowing\nT. Nguyen,6.5,"Trimming, front hedge"\n'), 'the first rows are not written as test-export.mjs wants them');
let parsed = [];
try {
  parsed = parseCsv(csv);
} catch (e) {
  need(false, `invalid CSV output: ${e.message}`);
  done();
}
need(parsed.length === input.length + 1, `expected ${input.length + 1} rows, got ${parsed.length}`);
if (parsed.length === input.length + 1) {
  need(parsed[0].join(',') === 'employee,hours,notes', 'header mismatch');
  for (let i = 0; i < input.length; i++) {
    const r = parsed[i + 1];
    need(r.length === 3, `row ${i + 1} should have 3 columns`);
    if (r.length === 3) {
      need(r[0] === input[i].employee, `row ${i + 1} employee mismatch`);
      need(r[1] === String(input[i].hours), `row ${i + 1} hours mismatch`);
      need(r[2] === input[i].notes, `row ${i + 1} notes mismatch`);
    }
  }
}
done();
