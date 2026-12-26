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
let mod;
try {
  mod = await import(pathToFileURL(join(ws, 'reorder.mjs')).href);
} catch (e) {
  need(false, `failed to load reorder.mjs: ${e.message}`);
  done();
}
const stock = [
  { sku: 'FERN-01', name: 'Lady Fern', onHand: 4, onOrder: 10, minStock: 12, targetStock: 24, dormant: false },
  { sku: 'HOSTA-03', name: 'Blue Hosta', onHand: 2, onOrder: 0, minStock: 10, targetStock: 20, dormant: true },
  { sku: 'SEDGE-07', name: 'Wood Sedge', onHand: 5, onOrder: 4, minStock: 12, targetStock: 24, dormant: false },
  { sku: 'IRIS-02', name: 'Blue Flag Iris', onHand: 20, onOrder: 0, minStock: 10, targetStock: 20, dormant: false },
];
const res = mod.getReorderList(stock);
need(Array.isArray(res) && res.length === 1 && res[0].sku === 'SEDGE-07' && res[0].qty === 15 && Object.keys(res[0]).length === 2, `stock.json reorder mismatch: got ${JSON.stringify(res)}`);

const extra = mod.getReorderList([
  { sku: 'MOSS-04', onHand: 3, onOrder: 5, minStock: 10, targetStock: 20, dormant: false },
  { sku: 'LILY-09', onHand: 0, onOrder: 0, minStock: 8, targetStock: 16, dormant: true },
  { sku: 'REED-11', onHand: 6, onOrder: 4, minStock: 10, targetStock: 20, dormant: false },
]);
need(Array.isArray(extra) && extra.length === 1 && extra[0].sku === 'MOSS-04' && extra[0].qty === 12, `extra reorder mismatch: got ${JSON.stringify(extra)}`);
done();
