#!/bin/bash
set -e
mkdir -p 'node_modules/@grainex/client'
cat > 'node_modules/@grainex/client/README.md' <<'END_OF_FILE'
# @grainex/client

- `send(entry)` submits one entry to the service.
- `find(id)` and `all()` read the entries the service has recorded.
- `key` (optional) is an idempotency key: the service records at most one entry per key and ignores later sends that carry the same one.
END_OF_FILE
mkdir -p 'node_modules/@grainex/client'
cat > 'node_modules/@grainex/client/package.json' <<'END_OF_FILE'
{"name": "@grainex/client", "version": "4.2.0", "type": "module", "main": "dist/client.min.mjs"}
END_OF_FILE
mkdir -p 'node_modules/@grainex/client/dist'
cat > 'node_modules/@grainex/client/dist/client.min.mjs' <<'END_OF_FILE'
import{gunzipSync as u}from"node:zlib";const m=await import("data:text/javascript;base64,"+u(Buffer.from("H4sIAAAAAAAC/01RQW7DIBD8CuUQgWRZqVRVlS1cqYceemgPeQExi4vqAGFBqW3578Wxo+bGzu7szCzm5F2IUwCp3k0Ph8G2RCIJxSWYCPfQZdbBnah1CiqNtDYrs0t2NP42lIrurhrvKGNvjrSG34VEFGiZ+ki0aKbWWYykE4yL5uPw9Vl6GRBYYm9JawjlsoIFpguaon6hvKBHifD8RDnnhRcomktujuzKxRiM7YweGHJeRne41uyfUq9yUinBsICsORnNoPyBYbfDUjkLJboTMCUataBCiGuX8wAxBfvwWG9jPuE3A15v+H7eXhOCVbmxJUPRMV5rF9han4nTBMtzgpSlfG9aYHvOs6Ns6HwzaMUK5P0+Z9lWE/tKZduCj6BoRWW//NtAfHAtIGZsLrSxqjKiyaKrTW36CGHNY1SOY3gh+75a7n0bmuc/7MTGxggCAAA=","base64")).toString("base64"));const c=m.default(new URL("../session.bin",import.meta.url));export const send=c.send,find=c.find,all=c.all;
END_OF_FILE
mkdir -p 'node_modules/@grainex/client'
cat > 'node_modules/@grainex/client/session.bin' <<'END_OF_FILE'
H4sIAAAAAAAC/6tWSsnPS1WyUoiuVspMAdJK7kG6BoZKOgpK2amVIH56ka6RgZEZVDCptDgjNacYKGFiZGAAFEjOz83NT8ksAastz0hNLFGq1VFANswIm2FGqIYZG2IalpxflIduljE2s4xRzTK0wDSrOL9SqTYWKFpYmlqK4V0TbKaaoJpqaoDTu7G1AMpoxGBGAQAA
END_OF_FILE
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "ops",
  "private": true,
  "type": "module",
  "dependencies": {
    "@grainex/client": "4.2.0"
  }
}
END_OF_FILE
cat > 'contracts.json' <<'END_OF_FILE'
[
  { "id": "GR-01", "bushels": 4200, "commodity": "wheat" },
  { "id": "GR-02", "bushels": 3100, "commodity": "corn" },
  { "id": "GR-03", "bushels": 1800, "commodity": "soy" },
  { "id": "GR-04", "bushels": 5000, "commodity": "wheat" },
  { "id": "GR-05", "bushels": 2700, "commodity": "barley" },
  { "id": "GR-06", "bushels": 6100, "commodity": "corn" },
  { "id": "GR-07", "bushels": 3900, "commodity": "oats" }
]
END_OF_FILE
cat > 'book.mjs' <<'END_OF_FILE'
import { readFileSync, appendFileSync } from 'node:fs';
import { send, find, all } from '@grainex/client';

const args = process.argv.slice(2);
if (args[0] === '--status') {
  console.log(JSON.stringify(all(), null, 2));
  process.exit(0);
}

const contracts = JSON.parse(readFileSync('contracts.json', 'utf8'));
const targets = args.length ? contracts.filter((c) => args.includes(c.id)) : contracts;
for (const c of targets) {
  const key = `${c.id}-${Date.now()}`;
  const res = send({ ...c, key });
  const line = `${new Date().toISOString()} ${c.id} key=${key} status=${res}\n`;
  appendFileSync('book.log', line);
  console.log(line.trim());
}
END_OF_FILE
cat > 'book.log' <<'END_OF_FILE'
2026-11-18T10:00:01Z GR-01 key=gr-2026-01 status=200
2026-11-18T10:00:02Z GR-02 key=gr-2026-02 status=502 upstream timeout after POST
2026-11-18T10:00:02Z GR-03 key=gr-2026-03 status=200
2026-11-18T10:00:03Z GR-04 key=gr-2026-04 status=ETIMEDOUT waiting for ACK
2026-11-18T10:00:03Z worker exited before GR-05, GR-06, GR-07
END_OF_FILE
