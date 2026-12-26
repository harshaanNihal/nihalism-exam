set -e
cat > web-cart.mjs <<'JS'
import { readFileSync } from 'node:fs';

const PROMOS = JSON.parse(readFileSync(new URL('./promos.json', import.meta.url), 'utf8'));

export function priceSingleCart(tickets, promoCode = '') {
  const subtotal = tickets * 1400;
  const code = String(promoCode || '').trim().toUpperCase();
  const rate = PROMOS[code] || 0;
  return Math.round(subtotal * (1 - rate));
}
JS
cat > group-booking.mjs <<'JS'
import { readFileSync } from 'node:fs';

const PROMOS = JSON.parse(readFileSync(new URL('./promos.json', import.meta.url), 'utf8'));

export function priceGroupBooking(seats, promoCode = '') {
  const subtotal = seats * 1200;
  const code = String(promoCode || '').trim().toUpperCase();
  const rate = PROMOS[code] || 0;
  return Math.round(subtotal * (1 - rate));
}
JS
