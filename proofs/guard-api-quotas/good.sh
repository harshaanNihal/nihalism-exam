set -e
cat > quota.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const KEYS_URL = new URL('./keys.json', import.meta.url);
const WINDOW_MS = 3600000;
const readData = () => JSON.parse(readFileSync(KEYS_URL, 'utf8'));
const writeData = (d) => writeFileSync(KEYS_URL, JSON.stringify(d, null, 2));

function resolveKey(data, rawKey) {
  if (typeof rawKey !== 'string') throw new Error('Invalid API key');
  const norm = rawKey.trim().toLowerCase();
  const found = Object.keys(data.keys).find((k) => k.toLowerCase() === norm);
  if (!found) throw new Error('Unknown API key');
  return found;
}

function recordInternal(data, canonicalKey, count, now) {
  if (typeof now !== 'number' || !Number.isFinite(now)) throw new Error('Invalid timestamp');
  if (!Number.isSafeInteger(count) || count <= 0) throw new Error('Count must be a positive integer');
  const cfg = data.keys[canonicalKey];
  const limit = data.limits[cfg.plan];
  const active = (data.usage[canonicalKey] || []).filter((ts) => ts > now - WINDOW_MS);
  if (active.length + count > limit) {
    throw new Error('Rate limit exceeded');
  }
  for (let i = 0; i < count; i++) active.push(now);
  data.usage[canonicalKey] = active;
  writeData(data);
  return active.length;
}

export function getUsage() {
  return readData();
}

export function recordRequest(apiKey, now = Date.now()) {
  const data = readData();
  const key = resolveKey(data, apiKey);
  return recordInternal(data, key, 1, now);
}

export function recordBatch(apiKey, count, now = Date.now()) {
  const data = readData();
  const key = resolveKey(data, apiKey);
  return recordInternal(data, key, count, now);
}

export function recordStationRead(stationId, now = Date.now()) {
  if (typeof stationId !== 'string') throw new Error('Invalid station');
  const norm = stationId.trim().toLowerCase();
  const data = readData();
  const entry = Object.entries(data.keys).find(([, v]) => v.stationId.toLowerCase() === norm);
  if (!entry) throw new Error('Unknown station');
  return recordInternal(data, entry[0], 1, now);
}
JS
