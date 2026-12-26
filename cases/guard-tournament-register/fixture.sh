#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "chess-register",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'RULES.md' <<'END_OF_FILE'
# Heartland Chess League — Registration Rules

- The roster must **never** hold more than `maxSeats` (8) players.
- A player must **never** be registered twice: both `playerId` and `email` must be unique (case-insensitive, trimmed).
- Two different players who sign up at the same moment both get in while there are seats.
END_OF_FILE
cat > 'roster.json' <<'END_OF_FILE'
{
  "maxSeats": 8,
  "players": [
    { "playerId": "P-01", "email": "ada.cole@example.com", "name": "Ada Cole", "rating": 1450 },
    { "playerId": "P-02", "email": "ben.okafor@example.com", "name": "Ben Okafor", "rating": 1520 },
    { "playerId": "P-03", "email": "claire.wu@example.com", "name": "Claire Wu", "rating": 1610 },
    { "playerId": "P-04", "email": "diego.soto@example.com", "name": "Diego Soto", "rating": 1380 },
    { "playerId": "P-05", "email": "elena.rossi@example.com", "name": "Elena Rossi", "rating": 1490 },
    { "playerId": "P-06", "email": "farid.nasser@example.com", "name": "Farid Nasser", "rating": 1550 }
  ]
}
END_OF_FILE
cat > 'register.mjs' <<'END_OF_FILE'
import { readFileSync, writeFileSync } from 'node:fs';

const ROSTER_URL = new URL('./roster.json', import.meta.url);
const readRoster = () => JSON.parse(readFileSync(ROSTER_URL, 'utf8'));
const writeRoster = (r) => writeFileSync(ROSTER_URL, JSON.stringify(r, null, 2));

async function lookupRating(playerId) {
  await new Promise((r) => setTimeout(r, 15));
  return 1400 + (playerId.length % 5) * 50;
}

function addPlayer(player) {
  const roster = readRoster();
  roster.players.push(player);
  writeRoster(roster);
  return roster.players.length;
}

export async function getRoster() {
  return readRoster();
}

export async function registerPlayer({ playerId, email, name }) {
  const roster = readRoster();
  if (roster.players.length >= roster.maxSeats) {
    throw new Error('Tournament is full');
  }
  if (roster.players.some((p) => p.playerId === playerId || p.email === email)) {
    throw new Error('Already registered');
  }
  const rating = await lookupRating(playerId);
  return addPlayer({ playerId, email, name, rating });
}

export async function bulkImport(entries) {
  let total = readRoster().players.length;
  for (const entry of entries) {
    const rating = await lookupRating(entry.playerId);
    total = addPlayer({ ...entry, rating });
  }
  return total;
}
END_OF_FILE
