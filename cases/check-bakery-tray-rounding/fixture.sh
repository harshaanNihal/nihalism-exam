#!/bin/bash
set -e
cat > 'packing-spec.md' <<'END_OF_FILE'
Brioche & Mill - Wholesale Roll Packing Spec (hello@briochemill.example.com)

- Standard half-dozen boxes hold 6 rolls each.
- `boxesNeeded(rolls)`: return `0` for `0` or fewer rolls; otherwise round up to whole boxes (e.g. 7 rolls -> 2 boxes). A partly filled box ships as a box of its own.
- `crateSummary(orderId, rolls)`: return `{ orderId, rolls, boxes }` where `boxes = boxesNeeded(rolls)`.
END_OF_FILE
cat > 'pack.mjs' <<'END_OF_FILE'
export function boxesNeeded(rolls) {
  return 0;
}

export function crateSummary(orderId, rolls) {
  return { orderId, rolls, boxes: boxesNeeded(rolls) };
}
END_OF_FILE
cat > 'test.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
import { boxesNeeded, crateSummary } from './pack.mjs';

assert.equal(boxesNeeded(0), 0);
assert.equal(boxesNeeded(6), 1);
assert.equal(boxesNeeded(12), 2);
assert.equal(boxesNeeded(14), 2);
assert.equal(boxesNeeded(18), 3);
assert.deepEqual(crateSummary('BM-104', 12), { orderId: 'BM-104', rolls: 12, boxes: 2 });
console.log('All packing checks passed.');
END_OF_FILE
