set -e
cat > cashbox.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const BOX_URL = new URL('./box.json', import.meta.url);
const readBox = () => JSON.parse(readFileSync(BOX_URL, 'utf8'));
const writeBox = (box) => writeFileSync(BOX_URL, JSON.stringify(box, null, 2));

export function getBox() {
  return readBox();
}

export function spend(amountCents, note, date) {
  if (typeof amountCents !== 'number' || amountCents <= 0 || amountCents > 15000) {
    throw new Error('Invalid amount');
  }
  const box = readBox();
  if (box.balanceCents - amountCents < 0) {
    throw new Error('Insufficient cashbox balance');
  }
  box.balanceCents -= amountCents;
  box.entries.push({ kind: 'spend', amountCents, note, date });
  writeBox(box);
  return box.balanceCents;
}

export function reimburseReceipt(items, date) {
  const total = items.reduce((sum, item) => sum + item.cents, 0);
  const box = readBox();
  box.balanceCents -= total;
  box.entries.push({ kind: 'receipt', amountCents: total, items, date });
  writeBox(box);
  return box.balanceCents;
}
JS
