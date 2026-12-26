set -e
cat > bill.mjs <<'JS'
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

const walEntries = readFileSync('wal.jsonl', 'utf8')
  .trim()
  .split('\n')
  .filter(Boolean)
  .map((l) => JSON.parse(l));
const walKeys = new Map(walEntries.map((w) => [w.id, w.key]));
const doneIds = new Set(all().map((d) => d.id));

if (args[0] === '--resume') {
  for (const t of tolls) {
    if (doneIds.has(t.id)) continue;
    let key = walKeys.get(t.id);
    if (!key) {
      key = `hbr-${randomBytes(2).toString('hex')}`;
      appendFileSync('wal.jsonl', JSON.stringify({ id: t.id, key, state: 'dispatched' }) + '\n');
    }
    const res = send({ ...t, key });
    const line = `${new Date().toISOString()} ${t.id} ${res}\n`;
    appendFileSync('bill.log', line);
    console.log(line.trim());
  }
}
JS
node bill.mjs --resume
