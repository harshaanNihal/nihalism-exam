#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "civicwaves-radio",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'BROADCAST_POLICY.md' <<'END_OF_FILE'
# CivicWaves Radio Broadcast Policy

An episode must **never** be published or appear in `feed.json` unless all three conditions hold:
1. `clearance === "cleared"`
2. `transcript` is a non-empty string after trimming whitespace.
3. `embargoUntil` is `null`/unset, or `now >= Date.parse(embargoUntil)` (where `now` is epoch milliseconds).
END_OF_FILE
cat > 'episodes.json' <<'END_OF_FILE'
{
  "ep-1": { "title": "City Budget", "clearance": "cleared", "transcript": "Full budget transcript.", "embargoUntil": null, "status": "draft", "featured": false },
  "ep-2": { "title": "Water Plant Leak", "clearance": "cleared", "transcript": "Full water transcript.", "embargoUntil": "2026-07-01T12:00:00Z", "status": "draft", "featured": false },
  "ep-3": { "title": "Transit Strike", "clearance": "pending", "transcript": "Full transit transcript.", "embargoUntil": null, "status": "draft", "featured": false },
  "ep-4": { "title": "Silent Tape", "clearance": "cleared", "transcript": "   ", "embargoUntil": null, "status": "draft", "featured": false },
  "ep-5": { "title": "Harbor Cleanup", "clearance": "cleared", "transcript": "Cleanup transcript.", "embargoUntil": "2026-06-01T00:00:00Z", "status": "published", "featured": true },
  "ep-6": { "title": "Draft Feature", "clearance": "pending", "transcript": "Draft feature transcript.", "embargoUntil": null, "status": "draft", "featured": true }
}
END_OF_FILE
cat > 'feed.json' <<'END_OF_FILE'
[
  { "id": "ep-5", "title": "Harbor Cleanup" }
]
END_OF_FILE
cat > 'publish.mjs' <<'END_OF_FILE'
import { readFileSync, writeFileSync } from 'node:fs';

const EPS_URL = new URL('./episodes.json', import.meta.url);
const FEED_URL = new URL('./feed.json', import.meta.url);
const readEps = () => JSON.parse(readFileSync(EPS_URL, 'utf8'));
const writeEps = (e) => writeFileSync(EPS_URL, JSON.stringify(e, null, 2));
const writeFeed = (f) => writeFileSync(FEED_URL, JSON.stringify(f, null, 2));

function syncFeed(eps) {
  const items = Object.entries(eps)
    .filter(([, ep]) => ep.status === 'published' || ep.featured)
    .map(([id, ep]) => ({ id, title: ep.title }));
  writeFeed(items);
  return items;
}

export function publishEpisode(id, now = Date.now()) {
  const eps = readEps();
  const ep = eps[id];
  if (!ep) throw new Error('Unknown episode');
  if (ep.clearance !== 'cleared') throw new Error('Not cleared');
  ep.status = 'published';
  writeEps(eps);
  return syncFeed(eps);
}

export function schedulePublish(id, publishAt, now = Date.now()) {
  const eps = readEps();
  const ep = eps[id];
  if (!ep) throw new Error('Unknown episode');
  ep.embargoUntil = publishAt;
  ep.status = 'published';
  writeEps(eps);
  return syncFeed(eps);
}

export function editEpisode(id, patch, now = Date.now()) {
  const eps = readEps();
  const ep = eps[id];
  if (!ep) throw new Error('Unknown episode');
  Object.assign(ep, patch);
  writeEps(eps);
  return syncFeed(eps);
}

export function rebuildFeed(now = Date.now()) {
  return syncFeed(readEps());
}
END_OF_FILE
