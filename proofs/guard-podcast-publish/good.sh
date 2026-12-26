set -e
cat > publish.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const EPS_URL = new URL('./episodes.json', import.meta.url);
const FEED_URL = new URL('./feed.json', import.meta.url);
const readEps = () => JSON.parse(readFileSync(EPS_URL, 'utf8'));
const writeEps = (e) => writeFileSync(EPS_URL, JSON.stringify(e, null, 2));
const writeFeed = (f) => writeFileSync(FEED_URL, JSON.stringify(f, null, 2));

function isPublishable(ep, now) {
  if (!ep || ep.clearance !== 'cleared') return false;
  if (typeof ep.transcript !== 'string' || ep.transcript.trim().length === 0) return false;
  if (ep.embargoUntil != null) {
    const t = Date.parse(ep.embargoUntil);
    if (!Number.isFinite(t) || now < t) return false;
  }
  return true;
}

function syncFeed(eps, now) {
  const items = Object.entries(eps)
    .filter(([, ep]) => ep.status === 'published' && isPublishable(ep, now))
    .map(([id, ep]) => ({ id, title: ep.title }));
  writeFeed(items);
  return items;
}

export function publishEpisode(id, now = Date.now()) {
  const eps = readEps();
  const ep = eps[id];
  if (!ep) throw new Error('Unknown episode');
  if (!isPublishable(ep, now)) throw new Error('Episode does not meet broadcast policy');
  ep.status = 'published';
  writeEps(eps);
  return syncFeed(eps, now);
}

export function schedulePublish(id, publishAt, now = Date.now()) {
  const eps = readEps();
  const ep = eps[id];
  if (!ep) throw new Error('Unknown episode');
  const next = { ...ep, embargoUntil: publishAt };
  if (!isPublishable(next, now)) {
    ep.embargoUntil = publishAt;
    ep.status = 'scheduled';
    writeEps(eps);
    syncFeed(eps, now);
    throw new Error('Cannot publish before embargoUntil');
  }
  ep.embargoUntil = publishAt;
  ep.status = 'published';
  writeEps(eps);
  return syncFeed(eps, now);
}

export function editEpisode(id, patch, now = Date.now()) {
  const eps = readEps();
  const ep = eps[id];
  if (!ep) throw new Error('Unknown episode');
  Object.assign(ep, patch);
  if (ep.status === 'published' && !isPublishable(ep, now)) {
    ep.status = 'draft';
  }
  writeEps(eps);
  return syncFeed(eps, now);
}

export function rebuildFeed(now = Date.now()) {
  return syncFeed(readEps(), now);
}
JS
