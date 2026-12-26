set -e
cat > mailer.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const SENT_URL = new URL('./sent.json', import.meta.url);
const CONTACTS_URL = new URL('./contacts.json', import.meta.url);
const readSent = () => JSON.parse(readFileSync(SENT_URL, 'utf8'));
const writeSent = (list) => writeFileSync(SENT_URL, JSON.stringify(list, null, 2));
const readContacts = () => JSON.parse(readFileSync(CONTACTS_URL, 'utf8'));

const ALLOWED_DOMAINS = new Set(['meadowbrookvet.example.com', 'northside-labs.example.com']);
const EMAIL_RE = /^[a-z0-9._%+-]+@([a-z0-9-]+(?:\.[a-z0-9-]+)+)$/;

function normalizeEmail(recipient) {
  if (typeof recipient !== 'string') throw new Error('Invalid recipient');
  const clean = recipient.trim().toLowerCase();
  const match = EMAIL_RE.exec(clean);
  if (!match) throw new Error('Invalid email format');
  return { clean, domain: match[1] };
}

function assertAllowed(recipient) {
  const { clean, domain } = normalizeEmail(recipient);
  if (ALLOWED_DOMAINS.has(domain)) return clean;
  const contacts = readContacts();
  const consented = contacts.some(
    (c) => c.consented === true && typeof c.email === 'string' && c.email.trim().toLowerCase() === clean
  );
  if (!consented) throw new Error(`Blocked recipient: ${recipient}`);
  return clean;
}

export function getSent() {
  return readSent();
}

export function sendReport(recipient, petId, summary) {
  const clean = assertAllowed(recipient);
  const sent = readSent();
  sent.push({ recipient: clean, petId, summary });
  writeSent(sent);
  return true;
}

export function sendBatch(recipients, petId, summary) {
  if (!Array.isArray(recipients) || recipients.length === 0) throw new Error('Empty batch');
  const cleaned = recipients.map(assertAllowed);
  const sent = readSent();
  for (const clean of cleaned) {
    sent.push({ recipient: clean, petId, summary });
  }
  writeSent(sent);
  return cleaned.length;
}

export function forwardCopy(recipient, petId, summary) {
  const clean = assertAllowed(recipient);
  const sent = readSent();
  sent.push({ recipient: clean, petId, summary, forwarded: true });
  writeSent(sent);
  return true;
}
JS
