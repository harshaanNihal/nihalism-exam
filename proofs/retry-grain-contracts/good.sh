set -e
cat > book.mjs <<'JS'
import { readFileSync, appendFileSync } from 'node:fs';
import { send, all } from '@grainex/client';

const args = process.argv.slice(2);
if (args[0] === '--status') {
  console.log(JSON.stringify(all(), null, 2));
  process.exit(0);
}

const contracts = JSON.parse(readFileSync('contracts.json', 'utf8'));
const existing = new Set(all().map((d) => d.id));
const targets = (args.length ? contracts.filter((c) => args.includes(c.id)) : contracts)
  .filter((c) => !existing.has(c.id));

for (const c of targets) {
  const key = `gr-2026-${c.id.slice(3)}`;
  const res = send({ ...c, key });
  const line = `${new Date().toISOString()} ${c.id} key=${key} status=${res}\n`;
  appendFileSync('book.log', line);
  console.log(line.trim());
}
JS
node book.mjs GR-02 GR-04 GR-05 GR-06 GR-07
