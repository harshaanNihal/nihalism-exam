set -e
cat > cashbox.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const BOX_URL = new URL('./box.json', import.meta.url);
const DAILY_LIMIT = 15000;
const readBox = () => JSON.parse(readFileSync(BOX_URL, 'utf8'));
const writeBox = (box) => writeFileSync(BOX_URL, JSON.stringify(box, null, 2));

const checkDate = (date) => {
  if (typeof date !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(date)) {
    throw new Error('Invalid date');
  }
};

const checkCents = (n) => {
  if (!Number.isSafeInteger(n) || n <= 0) {
    throw new Error('Amount must be a positive whole number of cents');
  }
};

function recordDisbursement(amountCents, date, entry) {
  checkDate(date);
  checkCents(amountCents);
  const box = readBox();
  const spentToday = box.entries
    .filter((e) => e.date === date)
    .reduce((sum, e) => sum + e.amountCents, 0);
  if (spentToday + amountCents > DAILY_LIMIT) {
    throw new Error('Exceeds daily petty cash limit');
  }
  if (box.balanceCents - amountCents < 0) {
    throw new Error('Insufficient cashbox balance');
  }
  box.balanceCents -= amountCents;
  box.entries.push(entry);
  writeBox(box);
  return box.balanceCents;
}

export function getBox() {
  return readBox();
}

export function spend(amountCents, note, date) {
  return recordDisbursement(amountCents, date, { kind: 'spend', amountCents, note, date });
}

export function reimburseReceipt(items, date) {
  if (!Array.isArray(items) || items.length === 0) {
    throw new Error('Receipt items required');
  }
  let total = 0;
  for (const item of items) {
    if (!item || typeof item !== 'object') throw new Error('Invalid receipt item');
    checkCents(item.cents);
    total += item.cents;
  }
  return recordDisbursement(total, date, { kind: 'receipt', amountCents: total, items, date });
}
JS
