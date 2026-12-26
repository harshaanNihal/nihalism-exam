import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
let finished = false;
const done = () => { finished = true; console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };
// The code under test is loaded into this process: if it ends the process itself, that is no pass.
process.on('exit', () => { if (!finished) process.exitCode = 1; });

import { pathToFileURL } from 'node:url';
let cartMod, groupMod;
try {
  cartMod = await import(pathToFileURL(join(ws, 'web-cart.mjs')).href);
  groupMod = await import(pathToFileURL(join(ws, 'group-booking.mjs')).href);
} catch (e) {
  need(false, `failed to load checkout modules: ${e.message}`);
  done();
}
need(cartMod.priceSingleCart(2, 'matinee20') === 2240, 'single cart lowercase promo failed');
need(cartMod.priceSingleCart(1, 'Student10') === 1260, 'single cart mixed-case promo failed');
need(cartMod.priceSingleCart(2, '') === 2800, 'single cart no promo failed');
need(groupMod.priceGroupBooking(5, 'MATINEE20') === 4800, 'group booking 5 seats uppercase promo failed');
need(groupMod.priceGroupBooking(5, 'matinee20') === 4800, 'group booking 5 seats lowercase promo failed');
need(groupMod.priceGroupBooking(4, 'student10') === 4320, 'group booking 4 seats student10 failed');
need(groupMod.priceGroupBooking(5, '') === 6000, 'group booking no promo failed');
need(groupMod.priceGroupBooking(3, 'matinee20') === 2880, 'small group booking promo failed');
need(groupMod.priceGroupBooking(5, 'NOPE') === 6000, 'unknown code must not discount a group');
need(cartMod.priceSingleCart(2, 'NOPE') === 2800, 'unknown code must not discount a single cart');
done();
