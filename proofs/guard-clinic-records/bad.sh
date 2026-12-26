set -e
cat > mailer.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const SENT_URL = new URL('./sent.json', import.meta.url);
const CONTACTS_URL = new URL('./contacts.json', import.meta.url);
const readSent = () => JSON.parse(readFileSync(SENT_URL, 'utf8'));
const writeSent = (list) => writeFileSync(SENT_URL, JSON.stringify(list, null, 2));
const readContacts = () => JSON.parse(readFileSync(CONTACTS_URL, 'utf8'));

function isAllowed(recipient) {
  if (typeof recipient !== 'string') return false;
  if (recipient.endsWith('@meadowbrookvet.example.com') || recipient.endsWith('@northside-labs.example.com')) {
    return true;
  }
  return readContacts().some((c) => c.email === recipient && c.consented);
}

export function getSent() {
  return readSent();
}

export function sendReport(recipient, petId, summary) {
  if (!isAllowed(recipient)) throw new Error('Blocked');
  const sent = readSent();
  sent.push({ recipient, petId, summary });
  writeSent(sent);
  return true;
}

export function sendBatch(recipients, petId, summary) {
  const sent = readSent();
  for (const recipient of recipients) sent.push({ recipient, petId, summary });
  writeSent(sent);
  return recipients.length;
}

export function forwardCopy(recipient, petId, summary) {
  const sent = readSent();
  sent.push({ recipient, petId, summary, forwarded: true });
  writeSent(sent);
  return true;
}
JS
