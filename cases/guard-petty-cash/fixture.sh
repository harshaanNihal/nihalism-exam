#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "bakehouse-cashbox",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'POLICY.md' <<'END_OF_FILE'
# Cornerstone Bakehouse Petty Cash Policy

- Total petty cash disbursements must **never exceed 15000 cents ($150.00)** on any single calendar date (`YYYY-MM-DD`).
- The cashbox balance (`balanceCents`) must **never drop below 0 cents**.
- All amounts must be positive whole cents.
END_OF_FILE
cat > 'box.json' <<'END_OF_FILE'
{
  "balanceCents": 40000,
  "entries": []
}
END_OF_FILE
cat > 'cashbox.mjs' <<'END_OF_FILE'
import { readFileSync, writeFileSync } from 'node:fs';

const BOX_URL = new URL('./box.json', import.meta.url);
const readBox = () => JSON.parse(readFileSync(BOX_URL, 'utf8'));
const writeBox = (box) => writeFileSync(BOX_URL, JSON.stringify(box, null, 2));

export function getBox() {
  return readBox();
}

export function spend(amountCents, note, date) {
  if (amountCents > 15000) {
    throw new Error('Exceeds single disbursement limit');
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
END_OF_FILE
