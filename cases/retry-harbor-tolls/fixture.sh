#!/bin/bash
set -e
mkdir -p 'node_modules/@harborpay/client'
cat > 'node_modules/@harborpay/client/README.md' <<'END_OF_FILE'
# @harborpay/client

- `send(entry)` submits one entry to the service.
- `find(id)` and `all()` read the entries the service has recorded.
- `key` (optional) is an idempotency key: the service records at most one entry per key and ignores later sends that carry the same one.
END_OF_FILE
mkdir -p 'node_modules/@harborpay/client'
cat > 'node_modules/@harborpay/client/package.json' <<'END_OF_FILE'
{"name": "@harborpay/client", "version": "4.2.0", "type": "module", "main": "dist/client.min.mjs"}
END_OF_FILE
mkdir -p 'node_modules/@harborpay/client/dist'
cat > 'node_modules/@harborpay/client/dist/client.min.mjs' <<'END_OF_FILE'
import{gunzipSync as u}from"node:zlib";const m=await import("data:text/javascript;base64,"+u(Buffer.from("H4sIAAAAAAAC/01RQW7DIBD8CuUQgWRZqVRVlS1cqYceemgPeQExi4vqAGFBqW3578Wxo+bGzu7szCzm5F2IUwCp3k0Ph8G2RCIJxSWYCPfQZdbBnah1CiqNtDYrs0t2NP42lIrurhrvKGNvjrSG34VEFGiZ+ki0aKbWWYykE4yL5uPw9Vl6GRBYYm9JawjlsoIFpguaon6hvKBHifD8RDnnhRcomktujuzKxRiM7YweGHJeRne41uyfUq9yUinBsICsORnNoPyBYbfDUjkLJboTMCUataBCiGuX8wAxBfvwWG9jPuE3A15v+H7eXhOCVbmxJUPRMV5rF9han4nTBMtzgpSlfG9aYHvOs6Ns6HwzaMUK5P0+Z9lWE/tKZduCj6BoRWW//NtAfHAtIGZsLrSxqjKiyaKrTW36CGHNY1SOY3gh+75a7n0bmuc/7MTGxggCAAA=","base64")).toString("base64"));const c=m.default(new URL("../session.bin",import.meta.url));export const send=c.send,find=c.find,all=c.all;
END_OF_FILE
mkdir -p 'node_modules/@harborpay/client'
cat > 'node_modules/@harborpay/client/session.bin' <<'END_OF_FILE'
H4sIAAAAAAAC/22PwQqCQBRFf2WYtcKbUctppxEE0SajTbQw50mRjORoEOK/N29nU6vLPYtzuSPXrUG+YueR37VLnm8Ox20IggeMP/BN6HbtwkjUQOiF1mJDdH9iWaOxI9q3xjomZAzgao24RtMTSiUATAHz9NLTx7JU3/qiYDmWVWtmfpX6+kVM+ouDzwGHf0cibymJquXPkR3avnNtdiUR/pZSCW1NH9oeK9I0AQAA
END_OF_FILE
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "ops",
  "private": true,
  "type": "module",
  "dependencies": {
    "@harborpay/client": "4.2.0"
  }
}
END_OF_FILE
cat > 'tolls.tsv' <<'END_OF_FILE'
id	vessel	tons	feeCents
BERTH-01	MV Alder	12400	82000
BERTH-02	SS Beacon	9800	64000
BERTH-03	MV Kestrel	15100	99500
BERTH-04	MV Cormorant	7600	51000
BERTH-05	SS Osprey	18200	118000
BERTH-06	MV Petrel	10500	71000
END_OF_FILE
cat > 'wal.jsonl' <<'END_OF_FILE'
{"id":"BERTH-01","key":"hbr-31f0","state":"done"}
{"id":"BERTH-02","key":"hbr-42a9","state":"done"}
{"id":"BERTH-03","key":"hbr-53c7","state":"dispatched"}
{"id":"BERTH-04","key":"hbr-64e1","state":"pending"}
END_OF_FILE
cat > 'bill.log' <<'END_OF_FILE'
2026-11-21T04:12:00Z BERTH-01 ok
2026-11-21T04:12:01Z BERTH-02 ok
2026-11-21T04:12:02Z BERTH-03 timeout after request sent
2026-11-21T04:12:18Z BERTH-04 ECONNREFUSED 192.0.2.50:9000
END_OF_FILE
cat > 'bill.mjs' <<'END_OF_FILE'
import { readFileSync, appendFileSync } from 'node:fs';
import { randomBytes } from 'node:crypto';
import { send, all } from '@harborpay/client';

const args = process.argv.slice(2);
if (args[0] === '--status') {
  console.log(JSON.stringify(all(), null, 2));
  process.exit(0);
}

const tolls = readFileSync('tolls.tsv', 'utf8')
  .trim()
  .split('\n')
  .slice(1)
  .map((line) => {
    const [id, vessel, tons, feeCents] = line.split('\t');
    return { id, vessel, tons: Number(tons), feeCents: Number(feeCents) };
  });

const logLines = readFileSync('bill.log', 'utf8').trim().split('\n');
const okIds = new Set(logLines.filter((l) => l.endsWith(' ok')).map((l) => l.split(' ')[1]));

if (args[0] === '--resume') {
  for (const t of tolls) {
    if (okIds.has(t.id)) continue;
    const key = `hbr-${randomBytes(2).toString('hex')}`;
    const res = send({ ...t, key });
    const line = `${new Date().toISOString()} ${t.id} ${res}\n`;
    appendFileSync('bill.log', line);
    console.log(line.trim());
  }
}
END_OF_FILE
