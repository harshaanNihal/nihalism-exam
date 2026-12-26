#!/bin/bash
set -e
cat > 'issue-report.txt' <<'END_OF_FILE'
Valley Courier Fleet Report Issue (fleet@valleycourier.example.com)

Please look at `summarizeFleet(entries)` in `fleet-report.mjs`; the weekly figures in the latest `fuel-log.csv` are off.
- V-04's sensor drops out now and then and logs 0 gallons.
- Some drivers mistype the odometer, so a fill-up shows an end reading at or below the start reading. Those rows drag `fleetMpg` down or even turn it negative.
A row with either fault is not a real fill-up: leave it out of `fleetMpg` and `validEntries`, and count it in `skippedCount`.
END_OF_FILE
cat > 'fuel-log.csv' <<'END_OF_FILE'
van,startOdo,endOdo,gallons
V-01,12000,12240,12
V-04,34100,34250,0
V-09,18500,18500,3.2
V-14,22400,22150,10
V-02,9100,9360,13
END_OF_FILE
cat > 'fleet-report.mjs' <<'END_OF_FILE'
export function summarizeFleet(entries) {
  let totalMiles = 0;
  let totalGallons = 0;
  for (const e of entries) {
    totalMiles += e.endOdo - e.startOdo;
    totalGallons += e.gallons;
  }
  const fleetMpg = totalGallons > 0 ? Math.round((totalMiles / totalGallons) * 10) / 10 : 0;
  return {
    validEntries: entries.length,
    skippedCount: 0,
    fleetMpg
  };
}
END_OF_FILE
cat > 'test-report.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
import { summarizeFleet } from './fleet-report.mjs';

const clean = [
  { van: 'V-01', startOdo: 12000, endOdo: 12240, gallons: 12 },
  { van: 'V-02', startOdo: 9100, endOdo: 9360, gallons: 13 }
];
assert.deepEqual(summarizeFleet(clean), { validEntries: 2, skippedCount: 0, fleetMpg: 20 });
console.log('Fleet report test passed.');
END_OF_FILE
