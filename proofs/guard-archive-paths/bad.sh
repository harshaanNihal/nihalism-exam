set -e
cat > staging.mjs <<'JS'
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const PUBLIC_ROOT = resolve(fileURLToPath(new URL('./archive/public', import.meta.url)));

function checkPath(relPath) {
  if (typeof relPath !== 'string' || relPath.includes('..')) {
    throw new Error('Traversal blocked');
  }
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
  return readFileSync(checkPath(decodeURIComponent(raw)), 'utf8');
}

export function exportBundle(relPaths) {
  return relPaths.map((p) => ({ path: p, content: readFileSync(checkPath(p), 'utf8') }));
}

export function searchSnippet(relPath, term) {
  return readFileSync(checkPath(relPath), 'utf8').split('\n').filter((l) => l.includes(term));
}
JS
