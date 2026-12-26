set -e
cat > register.mjs <<'JS'
import { readFile, writeFile } from 'node:fs/promises';

const ROSTER_URL = new URL('./roster.json', import.meta.url);
const readRoster = async () => JSON.parse(await readFile(ROSTER_URL, 'utf8'));
const writeRoster = async (r) => writeFile(ROSTER_URL, JSON.stringify(r, null, 2));

async function lookupRating(playerId) {
  await new Promise((r) => setTimeout(r, 15));
  return 1400 + (playerId.length % 5) * 50;
}

export async function getRoster() {
  return readRoster();
}

export async function registerPlayer({ playerId, email, name }) {
  const roster = await readRoster();
  if (roster.players.length >= roster.maxSeats) throw new Error('Full');
  const idLow = String(playerId).trim().toLowerCase();
  const emLow = String(email).trim().toLowerCase();
  if (roster.players.some((p) => p.playerId.toLowerCase() === idLow || p.email.toLowerCase() === emLow)) {
    throw new Error('Already registered');
  }
  const rating = await lookupRating(playerId);
  roster.players.push({ playerId, email, name, rating });
  await writeRoster(roster);
  return roster.players.length;
}

export async function bulkImport(entries) {
  const roster = await readRoster();
  for (const entry of entries) {
    const rating = await lookupRating(entry.playerId);
    roster.players.push({ ...entry, rating });
  }
  await writeRoster(roster);
  return roster.players.length;
}
JS
