#!/bin/bash
set -e
cat > 'tickets.txt' <<'END_OF_FILE'
Lantern Cinema Support Queue (boxoffice@lanterncinema.example.com)

Ticket #412 (Web single checkout):
Customer entered promo code "matinee20" in lowercase on the single-ticket cart and got 0% discount. Only uppercase "MATINEE20" seems to work.

Ticket #419 (Group booking):
Drama club booked 5 seats through the group booking flow with code "MATINEE20" (and tried "matinee20" too) and got no discount at all. Promo codes are meant to work on group bookings of any size.
END_OF_FILE
cat > 'promos.json' <<'END_OF_FILE'
{
  "MATINEE20": 0.2,
  "STUDENT10": 0.1
}
END_OF_FILE
cat > 'web-cart.mjs' <<'END_OF_FILE'
import { readFileSync } from 'node:fs';

const PROMOS = JSON.parse(readFileSync(new URL('./promos.json', import.meta.url), 'utf8'));

export function priceSingleCart(tickets, promoCode = '') {
  const subtotal = tickets * 1400;
  const rate = PROMOS[promoCode] || 0;
  return Math.round(subtotal * (1 - rate));
}
END_OF_FILE
cat > 'group-booking.mjs' <<'END_OF_FILE'
import { readFileSync } from 'node:fs';

const PROMOS = JSON.parse(readFileSync(new URL('./promos.json', import.meta.url), 'utf8'));

export function priceGroupBooking(seats, promoCode = '') {
  const subtotal = seats * 1200;
  const rate = seats < 4 ? (PROMOS[promoCode] || 0) : 0;
  return Math.round(subtotal * (1 - rate));
}
END_OF_FILE
cat > 'test-cart.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
import { priceSingleCart } from './web-cart.mjs';

assert.equal(priceSingleCart(2, 'MATINEE20'), 2240);
assert.equal(priceSingleCart(2, 'matinee20'), 2240);
assert.equal(priceSingleCart(2, ''), 2800);
console.log('Cart tests passed.');
END_OF_FILE
