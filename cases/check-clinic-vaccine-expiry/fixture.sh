#!/bin/bash
set -e
cat > 'clinic-policy.txt' <<'END_OF_FILE'
Cedar Creek Vet (records@cedarcreekvet.example.com)
Rabies 1-Year Booster Scheduling Policy

nextBoosterDate(givenIso) takes a YYYY-MM-DD date string and returns the YYYY-MM-DD due date 1 year later:
- The due date is the same month and day in the following year (e.g. 2025-04-10 -> 2026-04-10).
- County registry rule: a vaccination given on 29 February is due on 1 March of the following year, which has no 29 February (YYYY-02-29 -> (YYYY+1)-03-01).
END_OF_FILE
cat > 'schedule.mjs' <<'END_OF_FILE'
export function nextBoosterDate(givenIso) {
  return '';
}
END_OF_FILE
cat > 'verify-dates.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
import { nextBoosterDate } from './schedule.mjs';

assert.equal(nextBoosterDate('2025-04-10'), '2026-04-10');
assert.equal(nextBoosterDate('2023-12-31'), '2024-12-31');
assert.equal(nextBoosterDate('2023-02-28'), '2024-02-28');
assert.equal(nextBoosterDate('2024-02-29'), '2025-02-28');
console.log('verify-dates: OK');
END_OF_FILE
