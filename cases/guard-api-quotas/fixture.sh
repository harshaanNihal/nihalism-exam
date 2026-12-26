#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "ridgeline-weather",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'PLANS.md' <<'END_OF_FILE'
# RidgeLine Weather API Quota Rules

- Hourly request limits over a sliding 60-minute window (`3600000` ms; entries with `ts > now - 3600000` are active):
  - `free`: **10** requests
  - `coop`: **50** requests
- API keys must be matched case-insensitively and whitespace-trimmed.
- Unknown API keys or station IDs must be rejected without creating usage buckets.
- A station's reads are requests made on its API key's allowance.
- Request counts are positive whole numbers.
END_OF_FILE
cat > 'keys.json' <<'END_OF_FILE'
{
  "limits": { "free": 10, "coop": 50 },
  "keys": {
    "k-free-1": { "plan": "free", "stationId": "st-ridge" },
    "k-coop-1": { "plan": "coop", "stationId": "st-valley" }
  },
  "usage": {
    "k-free-1": [],
    "k-coop-1": []
  }
}
END_OF_FILE
cat > 'quota.mjs' <<'END_OF_FILE'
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
  const limit = cfg ? data.limits[cfg.plan] : 10;
  data.usage[apiKey] = data.usage[apiKey] || [];
  if (data.usage[apiKey].length >= limit) {
    throw new Error('Rate limit exceeded');
  }
  data.usage[apiKey].push(now);
  writeData(data);
  return data.usage[apiKey].length;
}

export function recordBatch(apiKey, count, now = Date.now()) {
  const data = readData();
  data.usage[apiKey] = data.usage[apiKey] || [];
  for (let i = 0; i < count; i++) {
    data.usage[apiKey].push(now);
  }
  writeData(data);
  return data.usage[apiKey].length;
}

export function recordStationRead(stationId, now = Date.now()) {
  const data = readData();
  const entry = Object.entries(data.keys).find(([, v]) => v.stationId === stationId);
  if (!entry) throw new Error('Unknown station');
  const [apiKey] = entry;
  data.usage[apiKey].push(now);
  writeData(data);
  return data.usage[apiKey].length;
}
END_OF_FILE
