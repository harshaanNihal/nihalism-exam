#!/bin/bash
set -e
cat > 'billing-rules.md' <<'END_OF_FILE'
Copper Kettle Catering - Invoice Calculation Rules (billing@copperkettle.example.com)

computeInvoiceTotal(items, options):
- `items` is an array of `{ qty, unitPriceCents }`.
- `options` is `{ member: boolean, delivery: boolean }`.
- `subtotal = sum(qty * unitPriceCents)`.
- If `member` is true, subtract a 10% member discount from `subtotal`, rounded to the nearest cent: `discounted = subtotal - Math.round(subtotal * 0.10)`.
- Sales tax is 8% of `discounted`, rounded to the nearest cent: `tax = Math.round(discounted * 0.08)`.
- Delivery is a flat 2500 cents ($25.00) when `delivery` is true, otherwise 0. The delivery fee is tax-exempt and not discounted.
- Return `discounted + tax + deliveryFee` (integer cents).
END_OF_FILE
cat > 'invoice.mjs' <<'END_OF_FILE'
export function computeInvoiceTotal(items, { member = false, delivery = false } = {}) {
  return 0;
}
END_OF_FILE
cat > 'invoice-test.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
import { computeInvoiceTotal } from './invoice.mjs';

assert.equal(computeInvoiceTotal([{ qty: 2, unitPriceCents: 2500 }], { member: false, delivery: true }), 7900);
assert.equal(computeInvoiceTotal([{ qty: 4, unitPriceCents: 2500 }], { member: true, delivery: false }), 9720);
assert.equal(computeInvoiceTotal([{ qty: 4, unitPriceCents: 2500 }], { member: true, delivery: true }), 12420);
console.log('Invoice tests passed.');
END_OF_FILE
