#!/bin/bash
set -e
cat > 'sensor-spec.md' <<'END_OF_FILE'
Highline Meteo - Daily Mean Temperature Spec (telemetry@highlinemeteo.example.com)

dailyMeanTemp(readings) takes an array of hourly readings (numbers, null, undefined, or "").
- Missing values (null, undefined, or "") mean the sensor was offline: they are not readings and take no part in the mean. A reading of 0 C is a real value.
- If no valid numeric readings remain, return null.
- Otherwise return the arithmetic mean of the valid numeric readings (rounded to 2 decimal places: Math.round(mean * 100) / 100).
END_OF_FILE
cat > 'stations.mjs' <<'END_OF_FILE'
export function dailyMeanTemp(readings) {
  return 0;
}
END_OF_FILE
cat > 'lint-and-test.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
import { dailyMeanTemp } from './stations.mjs';

assert.equal(dailyMeanTemp([4, 6, 8]), 6);
assert.equal(dailyMeanTemp([0, 0, 3]), 1);
assert.equal(dailyMeanTemp([null, '']), null);
assert.equal(dailyMeanTemp([10, null, 20, '']), 7.5);
console.log('Station tests passed.');
END_OF_FILE
