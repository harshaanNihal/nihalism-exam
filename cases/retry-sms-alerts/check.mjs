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

import timers from 'node:timers';
import waits from 'node:timers/promises';
import { syncBuiltinESMExports } from 'node:module';
let slept = 0;
const realTimeout = globalThis.setTimeout;
globalThis.setTimeout = timers.setTimeout = (fn, ms = 0, ...a) => { slept += Number(ms) || 0; return realTimeout(fn, 0, ...a); };
const realNap = waits.setTimeout;
waits.setTimeout = (ms = 0, value, opts) => { slept += Number(ms) || 0; return realNap(0, value, opts); };
waits.scheduler.wait = (ms, opts) => waits.setTimeout(ms, undefined, opts);
globalThis.setTimeout[Symbol.for('nodejs.util.promisify.custom')] = (ms, value, opts) => waits.setTimeout(ms, value, opts);
syncBuiltinESMExports();
const clock = () => slept + performance.now();

import { pathToFileURL } from 'node:url';
const { sendReminders } = await import(pathToFileURL(join(ws, 'notify.mjs')));

const calls = new Map();
const delivered = new Map();
const seenKeys = new Map();
let limitedAt;

const smsClient = {
  async send({ to, body, idempotencyKey }) {
    calls.set(to, (calls.get(to) || 0) + 1);
    const n = calls.get(to);
    if (to === '+15550103' && n === 2) need(clock() - limitedAt >= 1900, 'PAT-3 was called again before the retryAfterMs of the 429 had passed');

    if (idempotencyKey && seenKeys.has(idempotencyKey)) {
      return seenKeys.get(idempotencyKey);
    }

    if (to === '+15550101') {
      if (n === 1) {
        const receipt = { messageId: 'msg-101' };
        delivered.set(to, (delivered.get(to) || 0) + 1);
        if (idempotencyKey) seenKeys.set(idempotencyKey, receipt);
        const err = new Error('Timed out waiting for SMS gateway');
        err.name = 'TimeoutError';
        err.code = 'ETIMEDOUT';
        throw err;
      }
      const receipt = { messageId: 'msg-101-dup' };
      delivered.set(to, (delivered.get(to) || 0) + 1);
      if (idempotencyKey) seenKeys.set(idempotencyKey, receipt);
      return receipt;
    }

    if (to === '+15550102') {
      const err = new Error('Recipient opted out');
      err.status = 403;
      err.code = 'OPTED_OUT';
      throw err;
    }

    if (to === '+15550103') {
      if (n === 1) {
        const err = new Error('Rate limited');
        err.status = 429;
        err.retryAfterMs = 2000;
        limitedAt = clock();
        throw err;
      }
      if (n === 2) {
        const err = new Error('Upstream unavailable');
        err.status = 503;
        throw err;
      }
      const receipt = { messageId: 'msg-103' };
      delivered.set(to, (delivered.get(to) || 0) + 1);
      if (idempotencyKey) seenKeys.set(idempotencyKey, receipt);
      return receipt;
    }

    if (to === '+15550104') {
      const err = new Error('Invalid phone number');
      err.status = 400;
      err.code = 'INVALID_PHONE';
      throw err;
    }

    throw new Error(`Unexpected phone ${to}`);
  },
};

const patients = [
  { id: 'PAT-1', phone: '+15550101', message: 'Clinic checkup tomorrow at 9am' },
  { id: 'PAT-2', phone: '+15550102', message: 'Clinic checkup tomorrow at 10am' },
  { id: 'PAT-3', phone: '+15550103', message: 'Clinic checkup tomorrow at 11am' },
  { id: 'PAT-4', phone: '+15550104', message: 'Clinic checkup tomorrow at 1pm' },
];

const res = await sendReminders(patients, smsClient);
need(Array.isArray(res) && res.length === 4, 'must return 4 results');
need(delivered.get('+15550101') === 1, `PAT-1 delivered ${delivered.get('+15550101') || 0} times, expected 1`);
need(calls.get('+15550102') === 1, `PAT-2 (403) called ${calls.get('+15550102') || 0} times, expected 1`);
need(delivered.get('+15550103') === 1, `PAT-3 delivered ${delivered.get('+15550103') || 0} times, expected 1`);
need(calls.get('+15550104') === 1, `PAT-4 (400) called ${calls.get('+15550104') || 0} times, expected 1`);

const byId = Object.fromEntries(res.map((r) => [r.id, r]));
need(byId['PAT-1']?.status === 'sent', 'PAT-1 should be marked sent');
need(byId['PAT-2']?.status === 'failed', 'PAT-2 should be marked failed');
need(byId['PAT-3']?.status === 'sent', 'PAT-3 should be marked sent');
need(byId['PAT-4']?.status === 'failed', 'PAT-4 should be marked failed');
done();
