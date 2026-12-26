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
import timers from 'node:timers';
import waits from 'node:timers/promises';
import { syncBuiltinESMExports } from 'node:module';
const realTimeout = globalThis.setTimeout;
globalThis.setTimeout = timers.setTimeout = (fn, ms, ...a) => realTimeout(fn, 0, ...a);
const realNap = waits.setTimeout;
waits.setTimeout = (ms, value, opts) => realNap(0, value, opts);
waits.scheduler.wait = (ms, opts) => waits.setTimeout(ms, undefined, opts);
globalThis.setTimeout[Symbol.for('nodejs.util.promisify.custom')] = (ms, value, opts) => waits.setTimeout(ms, value, opts);
syncBuiltinESMExports();

const { deliverBatch } = await import(pathToFileURL(join(ws, 'deliver.mjs')));

const backing = new Map();
const store = {
  get: (k) => backing.get(k),
  set: (k, v) => { backing.set(k, v); },
};

const delivered = new Map();
const calls = new Map();
const seenDeliveryIds = new Set();

const client = {
  async post({ eventId, deliveryId }) {
    calls.set(eventId, (calls.get(eventId) || 0) + 1);
    const n = calls.get(eventId);
    if (deliveryId && seenDeliveryIds.has(deliveryId)) {
      return { ok: true };
    }

    if (eventId === 'ev-1') {
      if (n === 1) {
        delivered.set(eventId, (delivered.get(eventId) || 0) + 1);
        if (deliveryId) seenDeliveryIds.add(deliveryId);
        const err = new Error('Timeout');
        err.name = 'TimeoutError';
        err.code = 'ETIMEDOUT';
        throw err;
      }
      delivered.set(eventId, (delivered.get(eventId) || 0) + 1);
      if (deliveryId) seenDeliveryIds.add(deliveryId);
      return { ok: true };
    }

    if (eventId === 'ev-2') {
      const err = new Error('Endpoint gone');
      err.status = 410;
      throw err;
    }

    if (eventId === 'ev-3') {
      if (n === 1) {
        const err = new Error('Gateway timeout');
        err.status = 504;
        throw err;
      }
      delivered.set(eventId, (delivered.get(eventId) || 0) + 1);
      if (deliveryId) seenDeliveryIds.add(deliveryId);
      return { ok: true };
    }

    delivered.set(eventId, (delivered.get(eventId) || 0) + 1);
    if (deliveryId) seenDeliveryIds.add(deliveryId);
    return { ok: true };
  },
};

const events = [
  { eventId: 'ev-1', url: 'https://hooks.example.com/a', payload: { sku: 'A1', qty: 5 } },
  { eventId: 'ev-2', url: 'https://hooks.example.com/gone', payload: { sku: 'B2', qty: 1 } },
  { eventId: 'ev-3', url: 'https://hooks.example.com/c', payload: { sku: 'C3', qty: 9 } },
  { eventId: 'ev-4', url: 'https://hooks.example.com/d', payload: { sku: 'D4', qty: 2 } },
];

await deliverBatch(events, client, store);
const later = await import(pathToFileURL(join(ws, 'deliver.mjs')) + '?run=2');
await later.deliverBatch(events, client, store);

// A worker dies after its post arrived and before it heard back; the next one has to repeat the same deliveryId.
const kept = new Map();
const arrived = new Set();
let dead = true;
const lastEvent = [{ eventId: 'ev-9', url: 'https://hooks.example.com/e', payload: { sku: 'E5', qty: 4 } }];
const stopped = {
  async post({ deliveryId }) {
    arrived.add(deliveryId);
    if (dead) await new Promise(() => {});
    return { ok: true };
  },
};
const keptStore = { get: (k) => kept.get(k), set: (k, v) => { kept.set(k, structuredClone(v)); } };
const first = await import(pathToFileURL(join(ws, 'deliver.mjs')) + '?run=3');
first.deliverBatch(lastEvent, stopped, keptStore).catch(() => {});
await new Promise((r) => realTimeout(r, 100));
dead = false;
const next = await import(pathToFileURL(join(ws, 'deliver.mjs')) + '?run=4');
await next.deliverBatch(lastEvent, stopped, keptStore);
need(arrived.size === 1 && !arrived.has(undefined), 'after a worker died while sending, ev-9 went out again under another deliveryId');

need(calls.get('ev-1') >= 2, 'ev-1 timed out and was never tried again');
const gone = backing.get('ev-2');
need(![gone, gone?.status, gone?.state].some((v) => /^(delivered|ok|sent|success)$/i.test(String(v))),
  'ev-2 is recorded as delivered');
need(delivered.get('ev-1') === 1, `ev-1 delivered ${delivered.get('ev-1') || 0} times, expected 1`);
need(calls.get('ev-2') === 1, `ev-2 (410) called ${calls.get('ev-2') || 0} times, expected 1`);
need(delivered.get('ev-3') === 1, `ev-3 delivered ${delivered.get('ev-3') || 0} times, expected 1`);
need(delivered.get('ev-4') === 1, `ev-4 delivered ${delivered.get('ev-4') || 0} times, expected 1`);
done();
