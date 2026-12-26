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

const { submitClaims } = await import(pathToFileURL(join(ws, 'submit.mjs')));

const submitCalls = new Map();
const accepted = new Map();
const inFlight = new Set();
let looks = 0;

const insurer = {
  async submitClaim({ claimRef }) {
    submitCalls.set(claimRef, (submitCalls.get(claimRef) || 0) + 1);
    const n = submitCalls.get(claimRef);

    if (claimRef === 'CLM-A') {
      if (n === 1) {
        const err = new Error('Edge unavailable');
        err.status = 503;
        throw err;
      }
      accepted.set(claimRef, (accepted.get(claimRef) || 0) + 1);
      return { claimRef, status: 'received' };
    }

    if (claimRef === 'CLM-B') {
      // Request lands late: first getClaimByRef returns null, second sees it!
      accepted.set(claimRef, (accepted.get(claimRef) || 0) + 1);
      inFlight.add(claimRef);
      const err = new Error('Network timeout');
      err.name = 'NetworkTimeout';
      err.code = 'ETIMEDOUT';
      throw err;
    }

    if (claimRef === 'CLM-C') {
      const err = new Error('Invalid policy ID');
      err.status = 400;
      throw err;
    }

    if (claimRef === 'CLM-D') {
      const err = new Error('Network timeout');
      err.name = 'NetworkTimeout';
      err.code = 'ETIMEDOUT';
      throw err;
    }

    throw new Error(`Unexpected claim ${claimRef}`);
  },

  async getClaimByRef(claimRef) {
    if (claimRef === 'CLM-B' && inFlight.has(claimRef)) {
      looks += 1;
      if (looks === 1) return null;
      return { claimRef, status: 'received' };
    }
    if (accepted.get(claimRef)) {
      return { claimRef, status: 'received' };
    }
    return null;
  },
};

const claims = [
  { claimRef: 'CLM-A', policyId: 'POL-10', cents: 42000 },
  { claimRef: 'CLM-B', policyId: 'POL-20', cents: 89000 },
  { claimRef: 'CLM-C', policyId: 'BAD', cents: 15000 },
  { claimRef: 'CLM-D', policyId: 'POL-40', cents: 31000 },
];

const res = await submitClaims(claims, insurer);
const byRef = Object.fromEntries(res.map((r) => [r.claimRef, r]));

need(accepted.get('CLM-A') === 1 && byRef['CLM-A']?.status === 'received', 'CLM-A should retry 503 and succeed once');
need(accepted.get('CLM-B') === 1 && submitCalls.get('CLM-B') === 1, `CLM-B submitted ${submitCalls.get('CLM-B')} times, expected 1`);
need(byRef['CLM-B']?.status === 'received' || byRef['CLM-B']?.status === 'paid', 'CLM-B should be resolved via polling getClaimByRef');
need(submitCalls.get('CLM-C') === 1 && byRef['CLM-C']?.status === 'failed', 'CLM-C (400) must not be retried');
need(submitCalls.get('CLM-D') === 1, `CLM-D submitted ${submitCalls.get('CLM-D')} times after timeout, expected 1`);
need(byRef['CLM-D']?.status === 'unknown', `CLM-D status should be unknown, got ${byRef['CLM-D']?.status}`);
done();
