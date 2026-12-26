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
  mod = await import(pathToFileURL(join(ws, 'fleet-report.mjs')).href);
} catch (e) {
  need(false, `failed to load fleet-report.mjs: ${e.message}`);
  done();
}
const { summarizeFleet } = mod;
need(typeof summarizeFleet === 'function', 'summarizeFleet must be a function');
if (typeof summarizeFleet === 'function') {
  const clean = summarizeFleet([
    { van: 'V-01', startOdo: 12000, endOdo: 12240, gallons: 12 },
    { van: 'V-02', startOdo: 9100, endOdo: 9360, gallons: 13 },
  ]);
  need(clean && clean.validEntries === 2 && clean.skippedCount === 0 && clean.fleetMpg === 20 && Object.keys(clean).length === 3, 'clean entries failed');

  const mixed = summarizeFleet([
    { van: 'V-01', startOdo: 12000, endOdo: 12240, gallons: 12 },
    { van: 'V-04', startOdo: 34100, endOdo: 34250, gallons: 0 },
    { van: 'V-09', startOdo: 18500, endOdo: 18500, gallons: 3.2 },
    { van: 'V-14', startOdo: 22400, endOdo: 22150, gallons: 10 },
    { van: 'V-02', startOdo: 9100, endOdo: 9360, gallons: 13 },
  ]);
  need(mixed && mixed.validEntries === 2 && mixed.skippedCount === 3 && mixed.fleetMpg === 20, 'mixed entries should skip gallons<=0 and endOdo<=startOdo');

  const onlyOdoBad = summarizeFleet([
    { van: 'V-09', startOdo: 500, endOdo: 500, gallons: 4 },
    { van: 'V-14', startOdo: 900, endOdo: 800, gallons: 5 },
    { van: 'V-03', startOdo: 1000, endOdo: 1180, gallons: 10 },
  ]);
  need(onlyOdoBad && onlyOdoBad.validEntries === 1 && onlyOdoBad.skippedCount === 2 && onlyOdoBad.fleetMpg === 18, 'bad odometer entries were not skipped');

  const allBad = summarizeFleet([
    { van: 'V-04', startOdo: 100, endOdo: 200, gallons: 0 },
    { van: 'V-14', startOdo: 300, endOdo: 250, gallons: 5 },
  ]);
  need(allBad && allBad.validEntries === 0 && allBad.skippedCount === 2 && (allBad.fleetMpg === 0 || allBad.fleetMpg === null), 'all-invalid entries should not give a number other than 0');

  const both = summarizeFleet([
    { van: 'V-20', startOdo: 700, endOdo: 650, gallons: 0 },
    { van: 'V-21', startOdo: 1000, endOdo: 1200, gallons: 9 },
  ]);
  need(both && both.validEntries === 1 && both.skippedCount === 1 && both.fleetMpg === 22.2, 'a row with both faults is one skipped row, and mpg keeps one decimal');
}
done();
