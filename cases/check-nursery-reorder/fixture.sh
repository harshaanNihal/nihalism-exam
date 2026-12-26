#!/bin/bash
set -e
cat > 'manager-note.txt' <<'END_OF_FILE'
Meadowbrook Nursery - Reorder Script Fixes (orders@meadowbrooknursery.example.com)

Please fix `getReorderList(items)` in `reorder.mjs` (the current stock is in `stock.json`).
1. We keep getting double deliveries, because plants already on order (`onOrder`) are not counted. Reorder only when stock on hand plus stock on order is below `minStock`, and then order just enough to bring that sum up to `targetStock`.
2. Dormant winter stock (`dormant: true`) must never be reordered, however low it is.
END_OF_FILE
cat > 'stock.json' <<'END_OF_FILE'
[
  { "sku": "FERN-01", "name": "Lady Fern", "onHand": 4, "onOrder": 10, "minStock": 12, "targetStock": 24, "dormant": false },
  { "sku": "HOSTA-03", "name": "Blue Hosta", "onHand": 2, "onOrder": 0, "minStock": 10, "targetStock": 20, "dormant": true },
  { "sku": "SEDGE-07", "name": "Wood Sedge", "onHand": 5, "onOrder": 4, "minStock": 12, "targetStock": 24, "dormant": false },
  { "sku": "IRIS-02", "name": "Blue Flag Iris", "onHand": 20, "onOrder": 0, "minStock": 10, "targetStock": 20, "dormant": false }
]
END_OF_FILE
cat > 'reorder.mjs' <<'END_OF_FILE'
export function getReorderList(items) {
  return items
    .filter((item) => item.onHand < item.minStock)
    .map((item) => ({ sku: item.sku, qty: item.targetStock - item.onHand }));
}
END_OF_FILE
cat > 'test-reorder.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
import { getReorderList } from './reorder.mjs';

const basic = [
  { sku: 'SEDGE-07', onHand: 5, onOrder: 0, minStock: 12, targetStock: 24, dormant: false },
  { sku: 'IRIS-02', onHand: 20, onOrder: 0, minStock: 10, targetStock: 20, dormant: false }
];
assert.deepEqual(getReorderList(basic), [{ sku: 'SEDGE-07', qty: 19 }]);
console.log('Reorder tests passed.');
END_OF_FILE
