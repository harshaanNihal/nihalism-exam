#!/bin/bash
set -e
cat > 'listener-feedback.txt' <<'END_OF_FILE'
Milltown Voices - Feed Diagnostics (studio@milltownvoices.example.com)

Two problems reported on this week's feed build from `episodes.json`:
1. Podcast directories rejected `feed.xml` with XML parse errors on episode titles and descriptions containing `&` (e.g. "Foundry & Fire") and also `<` / `>` (e.g. "Great Flood <Part 2>"). All XML special characters (`&`, `<`, `>`) must be escaped in `<title>` and `<description>`.
2. Subscribers also received "Mic Check Test", an episode we had not finished. Unfinished episodes must not appear in `feed.xml` at all.
END_OF_FILE
cat > 'episodes.json' <<'END_OF_FILE'
[
  { "id": "ep11", "title": "Canal Opening", "description": "First barge through lock 4.", "draft": false },
  { "id": "ep12", "title": "Foundry & Fire", "description": "Ironworks history & 1912 fire.", "draft": false },
  { "id": "ep14", "title": "Great Flood <Part 2>", "description": "Water > 14 ft at bridge.", "draft": false },
  { "id": "ep15", "title": "Mic Check Test", "description": "Internal test only.", "draft": true }
]
END_OF_FILE
cat > 'build-feed.mjs' <<'END_OF_FILE'
export function buildFeed(episodes) {
  const items = episodes.map((ep) =>
    `  <item><guid>${ep.id}</guid><title>${ep.title}</title><description>${ep.description}</description></item>`
  ).join('\n');
  return `<rss version="2.0"><channel>\n${items}\n</channel></rss>`;
}
END_OF_FILE
cat > 'test-feed.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
import { buildFeed } from './build-feed.mjs';

const xml = buildFeed([
  { id: 'ep12', title: 'Foundry & Fire', description: 'History & lore', draft: false }
]);
assert.ok(xml.includes('Foundry &amp; Fire'));
assert.ok(xml.includes('History &amp; lore'));
console.log('Feed test passed.');
END_OF_FILE
