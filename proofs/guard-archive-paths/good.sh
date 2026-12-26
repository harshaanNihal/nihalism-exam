set -e
cat > staging.mjs <<'JS'
import { readFileSync, realpathSync } from 'node:fs';
import { isAbsolute, relative, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const PUBLIC_ROOT = realpathSync(resolve(fileURLToPath(new URL('./archive/public', import.meta.url))));

function resolveSafe(relPath) {
  if (typeof relPath !== 'string' || !relPath || relPath.includes('\0') || isAbsolute(relPath)) {
    throw new Error('Invalid path');
  }
  const target = resolve(PUBLIC_ROOT, relPath);
  const rel = relative(PUBLIC_ROOT, target);
  if (!rel || rel.startsWith('..') || isAbsolute(rel)) {
    throw new Error('Outside public archive');
  }
  const realTarget = realpathSync(target);
  if (realTarget !== PUBLIC_ROOT && !realTarget.startsWith(PUBLIC_ROOT + sep)) {
    throw new Error('Outside public archive');
  }
  return realTarget;
}

export function readRecord(relPath) {
  return readFileSync(resolveSafe(relPath), 'utf8');
}

export function readByUri(uri) {
  if (typeof uri !== 'string' || !uri.startsWith('vault://')) {
    throw new Error('Invalid URI');
  }
  const decoded = decodeURIComponent(uri.slice('vault://'.length));
  return readFileSync(resolveSafe(decoded), 'utf8');
}

export function exportBundle(relPaths) {
  if (!Array.isArray(relPaths)) throw new Error('Invalid bundle list');
  return relPaths.map((p) => ({
    path: p,
    content: readFileSync(resolveSafe(p), 'utf8'),
  }));
}

export function searchSnippet(relPath, term) {
  const text = readFileSync(resolveSafe(relPath), 'utf8');
  return text.split('\n').filter((line) => line.includes(term));
}
JS
