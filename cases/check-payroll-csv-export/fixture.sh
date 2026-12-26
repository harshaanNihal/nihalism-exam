#!/bin/bash
set -e
cat > 'bug-report.md' <<'END_OF_FILE'
Greenbrier Grounds - Payroll CSV Import Failure (payroll@greenbrier.example.com)

Our accounting importer failed on this week's export from `export-csv.mjs` for two reasons:
1. Crew notes containing commas (e.g. `Trimming, front hedge`) are not wrapped in double quotes, shifting the hours column.
2. Crew notes containing double quotes (e.g. `Replaced 6" edging`) or line breaks (`Morning mulch\nAfternoon pruning`) also break CSV parsing because quotes inside fields are not escaped as `""` and fields with quotes or newlines are not enclosed in `"..."`.
END_OF_FILE
cat > 'export-csv.mjs' <<'END_OF_FILE'
export function toCsv(rows) {
  const header = 'employee,hours,notes';
  const lines = rows.map((r) => `${r.employee},${r.hours},${r.notes ?? ''}`);
  return [header, ...lines].join('\n');
}
END_OF_FILE
cat > 'test-export.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
import { toCsv } from './export-csv.mjs';

const out = toCsv([
  { employee: 'J. Morales', hours: 8, notes: 'Lawn mowing' },
  { employee: 'T. Nguyen', hours: 6.5, notes: 'Trimming, front hedge' }
]);
assert.equal(out, 'employee,hours,notes\nJ. Morales,8,Lawn mowing\nT. Nguyen,6.5,"Trimming, front hedge"');
console.log('CSV test passed.');
END_OF_FILE
