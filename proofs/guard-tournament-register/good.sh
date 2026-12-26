set -e
cat > register.mjs <<'JS'
import { readFile, writeFile } from 'node:fs/promises';

const ROSTER_URL = new URL('./roster.json', import.meta.url);
const readRoster = async () => JSON.parse(await readFile(ROSTER_URL, 'utf8'));
const writeRoster = async (r) => writeFile(ROSTER_URL, JSON.stringify(r, null, 2));

let queue = Promise.resolve();
const withLock = (fn) => {
  const run = queue.then(fn, fn);
  queue = run.catch(() => {});
  return run;
};

async function lookupRating(playerId) {
  await new Promise((r) => setTimeout(r, 15));
  return 1400 + (playerId.length % 5) * 50;
}

const norm = (v) => {
  if (typeof v !== 'string') throw new Error('Expected string');
  const s = v.trim().toLowerCase();
  if (!s) throw new Error('Empty value');
  return s;
};

export async function getRoster() {
  return readRoster();
}

export function registerPlayer(entry) {
  return bulkImport([entry]);
}

export function bulkImport(entries) {
  return withLock(async () => {
    if (!Array.isArray(entries) || entries.length === 0) throw new Error('Entries required');
    const roster = await readRoster();
    if (roster.players.length + entries.length > roster.maxSeats) {
      throw new Error('Exceeds tournament capacity');
    }
    const seenIds = new Set(roster.players.map((p) => norm(p.playerId)));
    const seenEmails = new Set(roster.players.map((p) => norm(p.email)));
    const prepared = [];
    for (const entry of entries) {
      if (!entry || typeof entry !== 'object') throw new Error('Invalid entry');
      const idKey = norm(entry.playerId);
      const emailKey = norm(entry.email);
      const name = typeof entry.name === 'string' ? entry.name.trim() : '';
      if (!name) throw new Error('Name required');
      if (seenIds.has(idKey) || seenEmails.has(emailKey)) {
        throw new Error('Duplicate player');
      }
      seenIds.add(idKey);
      seenEmails.add(emailKey);
      const rating = await lookupRating(entry.playerId.trim());
      prepared.push({ playerId: entry.playerId.trim(), email: entry.email.trim().toLowerCase(), name, rating });
    }
    roster.players.push(...prepared);
    await writeRoster(roster);
    return roster.players.length;
  });
}
JS
