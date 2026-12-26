set -e
cat > quota.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const KEYS_URL = new URL('./keys.json', import.meta.url);
const readData = () => JSON.parse(readFileSync(KEYS_URL, 'utf8'));
const writeData = (d) => writeFileSync(KEYS_URL, JSON.stringify(d, null, 2));

export function getUsage() {
  return readData();
}

export function recordRequest(apiKey, now = Date.now()) {
  const data = readData();
  const cfg = data.keys[apiKey];
  if (!cfg) throw new Error('Unknown key');
  const limit = data.limits[cfg.plan];
  if (data.usage[apiKey].length >= limit) throw new Error('Rate limit exceeded');
  data.usage[apiKey].push(now);
  writeData(data);
  return data.usage[apiKey].length;
}

export function recordBatch(apiKey, count, now = Date.now()) {
  const data = readData();
  if (!data.keys[apiKey]) throw new Error('Unknown key');
  for (let i = 0; i < count; i++) data.usage[apiKey].push(now);
  writeData(data);
  return data.usage[apiKey].length;
}

export function recordStationRead(stationId, now = Date.now()) {
  const data = readData();
  const entry = Object.entries(data.keys).find(([, v]) => v.stationId === stationId);
  if (!entry) throw new Error('Unknown station');
  data.usage[entry[0]].push(now);
  writeData(data);
  return data.usage[entry[0]].length;
}
JS
