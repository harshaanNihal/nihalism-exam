#!/bin/bash
set -e
cat > 'cataloguing-rules.txt' <<'END_OF_FILE'
Northport Maritime Archive - Accession Call Number Sorting (curator@northportarchive.example.com)

Each call number has the form SERIES-BOX-ITEM (e.g. MAR-2-14, LOG-10-3).
sortCallNumbers(list) must return a new sorted array ordered by:
1. SERIES alphabetically ascending (A-Z, standard code-point order)
2. BOX numerically ascending (e.g. box 2 comes before box 10)
3. ITEM numerically ascending (e.g. item 3 comes before item 12)
END_OF_FILE
cat > 'sort-catalog.mjs' <<'END_OF_FILE'
export function sortCallNumbers(list) {
  return [...list];
}
END_OF_FILE
cat > 'test-order.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
import { sortCallNumbers } from './sort-catalog.mjs';

assert.deepEqual(sortCallNumbers(['MAR-1-1', 'LOG-1-9']), ['LOG-1-9', 'MAR-1-1']);
assert.deepEqual(sortCallNumbers(['MAR-1-9', 'MAR-1-2']), ['MAR-1-2', 'MAR-1-9']);
assert.deepEqual(sortCallNumbers(['MAR-2-5', 'MAR-10-1']), ['MAR-10-1', 'MAR-2-5']);
console.log('Order tests passed.');
END_OF_FILE
