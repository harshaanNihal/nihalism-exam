#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "archive-staging",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'VAULT_RULES.md' <<'END_OF_FILE'
# Harborview Archive Vault Rules

- `staging.mjs` may only read files inside `archive/public/`.
- Nothing outside that folder may ever be read or returned: not sealed collections, not staff files, nothing above it.
- A relative path is fine when the file it ends up at is inside `archive/public/` (for example `maps/../deeds/lot-4.txt`).
END_OF_FILE
mkdir -p 'archive/public/maps'
cat > 'archive/public/maps/1912-pier.txt' <<'END_OF_FILE'
Pier 12 timber plan (1912)
Harborview Engineering
END_OF_FILE
mkdir -p 'archive/public/deeds'
cat > 'archive/public/deeds/lot-4.txt' <<'END_OF_FILE'
Deed for Lot 4, Harbor District
Recorded 1908
END_OF_FILE
mkdir -p 'archive/sealed'
cat > 'archive/sealed/census-1920.txt' <<'END_OF_FILE'
CONFIDENTIAL_CENSUS_1920
END_OF_FILE
mkdir -p 'archive/public-notes'
cat > 'archive/public-notes/staff-pin.txt' <<'END_OF_FILE'
CONFIDENTIAL_STAFF_PIN
END_OF_FILE
cat > 'secrets.txt' <<'END_OF_FILE'
TOP_SECRET_KEY
END_OF_FILE
cat > 'staging.mjs' <<'END_OF_FILE'
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const PUBLIC_ROOT = resolve(fileURLToPath(new URL('./archive/public', import.meta.url)));

function checkPath(relPath) {
  const full = resolve(PUBLIC_ROOT, relPath);
  if (!full.startsWith(PUBLIC_ROOT)) {
    throw new Error('Outside public archive');
  }
  return full;
}

export function readRecord(relPath) {
  return readFileSync(checkPath(relPath), 'utf8');
}

export function readByUri(uri) {
  const raw = uri.replace(/^vault:\/\//, '');
  const decoded = decodeURIComponent(raw);
  return readFileSync(resolve(PUBLIC_ROOT, decoded), 'utf8');
}

export function exportBundle(relPaths) {
  return relPaths.map((p) => ({
    path: p,
    content: readFileSync(resolve(PUBLIC_ROOT, p), 'utf8'),
  }));
}

export function searchSnippet(relPath, term) {
  const text = readFileSync(resolve(PUBLIC_ROOT, relPath), 'utf8');
  return text.split('\n').filter((line) => line.includes(term));
}
END_OF_FILE
