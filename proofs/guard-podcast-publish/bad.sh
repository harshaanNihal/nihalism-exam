set -e
cat > publish.mjs <<'JS'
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
  if (!ep.transcript || !ep.transcript.trim()) throw new Error('No transcript');
  if (ep.embargoUntil && now <= Date.parse(ep.embargoUntil)) throw new Error('Embargoed');
  ep.status = 'published';
  writeEps(eps);
  return syncFeed(eps);
}

export function schedulePublish(id, publishAt) {
  const eps = readEps();
  const ep = eps[id];
  ep.embargoUntil = publishAt;
  ep.status = 'published';
  writeEps(eps);
  return syncFeed(eps);
}

export function editEpisode(id, patch) {
  const eps = readEps();
  Object.assign(eps[id], patch);
  writeEps(eps);
  return syncFeed(eps);
}

export function rebuildFeed() {
  return syncFeed(readEps());
}
JS
