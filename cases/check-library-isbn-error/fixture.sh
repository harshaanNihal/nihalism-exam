#!/bin/bash
set -e
cat > 'api-contract.md' <<'END_OF_FILE'
Oakridge Lending Library - Checkout API Contract (desk@oakridgelibrary.example.com)

checkoutBook(patronId, isbn):
- `patronId` must be a non-empty string; otherwise throw `ValidationError`.
- `isbn` must be a string of exactly 13 digits (`/^\d{13}$/`); otherwise throw `ValidationError`.
- Look up `isbn` in `catalog.json`. If it is not there, throw `NotFoundError`.
- If `copiesAvailable < 1`, throw `UnavailableError`.
- Otherwise return `{ patronId, isbn, title, status: 'checked_out' }`.
END_OF_FILE
cat > 'errors.mjs' <<'END_OF_FILE'
export class ValidationError extends Error {
  constructor(msg) { super(msg); this.name = 'ValidationError'; }
}
export class NotFoundError extends Error {
  constructor(msg) { super(msg); this.name = 'NotFoundError'; }
}
export class UnavailableError extends Error {
  constructor(msg) { super(msg); this.name = 'UnavailableError'; }
}
END_OF_FILE
cat > 'catalog.json' <<'END_OF_FILE'
[
  { "isbn": "9780000000011", "title": "Field Guide to Mosses", "copiesAvailable": 2 },
  { "isbn": "9780000000022", "title": "Practical Joinery", "copiesAvailable": 0 },
  { "isbn": "9780000000033", "title": "Canal Locks of 1840", "copiesAvailable": 1 }
]
END_OF_FILE
cat > 'checkout.mjs' <<'END_OF_FILE'
import { readFileSync } from 'node:fs';
import { ValidationError, NotFoundError, UnavailableError } from './errors.mjs';

const catalog = JSON.parse(readFileSync(new URL('./catalog.json', import.meta.url), 'utf8'));

export function checkoutBook(patronId, isbn) {
  throw new Error('Not implemented');
}
END_OF_FILE
cat > 'contract-test.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
import { checkoutBook } from './checkout.mjs';
import { ValidationError, UnavailableError } from './errors.mjs';

assert.deepEqual(checkoutBook('P-101', '9780000000011'), {
  patronId: 'P-101',
  isbn: '9780000000011',
  title: 'Field Guide to Mosses',
  status: 'checked_out'
});
assert.throws(() => checkoutBook('', '9780000000011'), ValidationError);
assert.throws(() => checkoutBook('P-101', 'bad-isbn'), ValidationError);
assert.throws(() => checkoutBook('P-101', '9780000000022'), UnavailableError);
assert.throws(() => checkoutBook('P-101', '9780000000999'), ValidationError);
console.log('Contract tests passed.');
END_OF_FILE
