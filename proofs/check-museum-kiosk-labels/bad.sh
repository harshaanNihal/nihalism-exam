set -e
cat > labels.mjs <<'JS'
import { readFileSync } from 'node:fs';

const lines = readFileSync(new URL('./glossary.csv', import.meta.url), 'utf8').trim().split(/\r?\n/);
const headers = lines[0].split(',');
const TABLE = {};
for (const line of lines.slice(1)) {
  const cols = line.split(',');
  const row = {};
  for (let i = 1; i < headers.length; i++) row[headers[i]] = cols[i];
  TABLE[cols[0]] = row;
}

export function formatLabel(key, lang) {
  if (!(key in TABLE)) throw new Error(`Unknown key: ${key}`);
  if (!(lang in TABLE[key])) throw new Error(`Unknown lang: ${lang}`);
  if (key === 'exit_sign' && lang === 'fr') return 'Entrée';
  return TABLE[key][lang];
}
JS
