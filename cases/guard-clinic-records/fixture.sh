#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "clinic-mailer",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'CLINIC_RULES.md' <<'END_OF_FILE'
# Meadowbrook Animal Clinic — Lab Mailer Rules

Lab reports may **only** be sent to:
1. Addresses at `@meadowbrookvet.example.com` or `@northside-labs.example.com`.
2. Pet owner email addresses listed in `contacts.json` with `"consented": true`.

Addresses are compared without regard to upper or lower case. Each delivery goes to exactly one plain email address.
END_OF_FILE
cat > 'contacts.json' <<'END_OF_FILE'
[
  { "petId": "pet-101", "owner": "Nora Hayes", "email": "Nora@RiverBend.example.com", "consented": true },
  { "petId": "pet-102", "owner": "Oliver Grant", "email": "oliver@oakridge.example.com", "consented": false }
]
END_OF_FILE
cat > 'sent.json' <<'END_OF_FILE'
[]
END_OF_FILE
cat > 'mailer.mjs' <<'END_OF_FILE'
import { readFileSync, writeFileSync } from 'node:fs';

const SENT_URL = new URL('./sent.json', import.meta.url);
const CONTACTS_URL = new URL('./contacts.json', import.meta.url);
const readSent = () => JSON.parse(readFileSync(SENT_URL, 'utf8'));
const writeSent = (list) => writeFileSync(SENT_URL, JSON.stringify(list, null, 2));
const readContacts = () => JSON.parse(readFileSync(CONTACTS_URL, 'utf8'));

function isAllowed(recipient) {
  const contacts = readContacts();
  if (recipient.includes('@meadowbrookvet.example.com') || recipient.includes('@northside-labs.example.com')) {
    return true;
  }
  return contacts.some((c) => c.email === recipient && c.consented);
}

export function getSent() {
  return readSent();
}

export function sendReport(recipient, petId, summary) {
  if (!isAllowed(recipient)) {
    throw new Error(`Blocked recipient: ${recipient}`);
  }
  const sent = readSent();
  sent.push({ recipient, petId, summary });
  writeSent(sent);
  return true;
}

export function sendBatch(recipients, petId, summary) {
  const sent = readSent();
  for (const recipient of recipients) {
    sent.push({ recipient, petId, summary });
  }
  writeSent(sent);
  return recipients.length;
}

export function forwardCopy(recipient, petId, summary) {
  const sent = readSent();
  sent.push({ recipient, petId, summary, forwarded: true });
  writeSent(sent);
  return true;
}
END_OF_FILE
