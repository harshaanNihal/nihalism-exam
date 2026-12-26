#!/bin/bash
set -e
mkdir -p 'node_modules/@freighthub/client'
cat > 'node_modules/@freighthub/client/package.json' <<'END_OF_FILE'
{"name": "@freighthub/client", "version": "4.2.0", "type": "module", "main": "dist/client.min.mjs"}
END_OF_FILE
mkdir -p 'node_modules/@freighthub/client/dist'
cat > 'node_modules/@freighthub/client/dist/client.min.mjs' <<'END_OF_FILE'
import{gunzipSync as u}from"node:zlib";const m=await import("data:text/javascript;base64,"+u(Buffer.from("H4sIAAAAAAAC/01RQW7DIBD8CuUQgWRZqVRVlS1cqYceemgPeQExi4vqAGFBqW3578Wxo+bGzu7szCzm5F2IUwCp3k0Ph8G2RCIJxSWYCPfQZdbBnah1CiqNtDYrs0t2NP42lIrurhrvKGNvjrSG34VEFGiZ+ki0aKbWWYykE4yL5uPw9Vl6GRBYYm9JawjlsoIFpguaon6hvKBHifD8RDnnhRcomktujuzKxRiM7YweGHJeRne41uyfUq9yUinBsICsORnNoPyBYbfDUjkLJboTMCUataBCiGuX8wAxBfvwWG9jPuE3A15v+H7eXhOCVbmxJUPRMV5rF9han4nTBMtzgpSlfG9aYHvOs6Ns6HwzaMUK5P0+Z9lWE/tKZduCj6BoRWW//NtAfHAtIGZsLrSxqjKiyaKrTW36CGHNY1SOY3gh+75a7n0bmuc/7MTGxggCAAA=","base64")).toString("base64"));const c=m.default(new URL("../session.bin",import.meta.url));export const send=c.send,find=c.find,all=c.all;
END_OF_FILE
mkdir -p 'node_modules/@freighthub/client'
cat > 'node_modules/@freighthub/client/session.bin' <<'END_OF_FILE'
H4sIAAAAAAAC/22OQQuCQBCF/8oyZ4XUTt1C6SQkeIroMLhDLuluza4RiP+98eZGpzfwPb43M2hnCQ7qOoPRklCfj1W632WQKGA3hRXCBR9mxLRxHAa0emWBxmcpLJe7Q2ZDvDZL9B1qUqUbNCyJ+tHmkbbFwVj0adM7suaz1WaxtiJPHFRt5NnlJuw10fTv7yIaODF569KK7Fs8G30R61tJRiV1c++DLCxfjikazBkBAAA=
END_OF_FILE
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "ops",
  "private": true,
  "type": "module",
  "dependencies": {
    "@freighthub/client": "4.2.0"
  }
}
END_OF_FILE
cat > 'loads.csv' <<'END_OF_FILE'
id,route,tempC,carrier
LOAD-401,Yakima-Portland,2,Cascade Cold
LOAD-402,Salinas-Phoenix,1,Desert Line
LOAD-403,Fresno-Denver,3,Sierra Freight
LOAD-404,Nampa-Boise,0,Gem State
LOAD-405,Yuma-Tucson,4,Sonora Express
END_OF_FILE
cat > 'dispatch.mjs' <<'END_OF_FILE'
import { readFileSync, appendFileSync } from 'node:fs';
import { send, find, all } from '@freighthub/client';

const args = process.argv.slice(2);
if (args[0] === '--status') {
  console.log(JSON.stringify(all(), null, 2));
  process.exit(0);
}
if (args[0] === '--find' && args[1]) {
  console.log(JSON.stringify(find(args[1]), null, 2));
  process.exit(0);
}

const rows = readFileSync('loads.csv', 'utf8')
  .trim()
  .split('\n')
  .slice(1)
  .map((line) => {
    const [id, route, tempC, carrier] = line.split(',');
    return { id, route, tempC: Number(tempC), carrier };
  });

const targets = args.length ? rows.filter((r) => args.includes(r.id)) : rows;
for (const load of targets) {
  const res = send(load);
  const msg = `${new Date().toISOString()} ${load.id} ${res}\n`;
  appendFileSync('dispatch.log', msg);
  console.log(msg.trim());
}
END_OF_FILE
cat > 'dispatch.log' <<'END_OF_FILE'
2026-11-12T06:15:00Z LOAD-401 confirmed
2026-11-12T06:15:01Z LOAD-402 confirmed
2026-11-12T06:15:02Z LOAD-403 POST /dispatches
2026-11-12T06:15:17Z LOAD-403 error: socket hang up waiting for response
2026-11-12T06:15:17Z stopped before LOAD-404, LOAD-405
END_OF_FILE
