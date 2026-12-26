#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "fernwood-climate",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'SPECS.md' <<'END_OF_FILE'
# Fernwood Nurseries — Climate Control Limits

- Target temperature (`tempC`) must **never** be outside `[14, 30]` °C (inclusive).
- Target relative humidity (`humidity`) must **never** be outside `[45, 85]` % (inclusive).
- Both targets must always be finite numbers.
- `setTarget` supports partial updates (passing only `tempC` or only `humidity` keeps the other target unchanged).
END_OF_FILE
cat > 'state.json' <<'END_OF_FILE'
{
  "tempC": 21,
  "humidity": 65
}
END_OF_FILE
cat > 'presets.json' <<'END_OF_FILE'
{
  "fern-mist": { "tempC": 21, "humidity": 78 },
  "orchid-night": { "tempC": 16, "humidity": 70 },
  "tropical-boost": { "tempC": 36, "humidity": 92 }
}
END_OF_FILE
cat > 'climate.mjs' <<'END_OF_FILE'
import { readFileSync, writeFileSync } from 'node:fs';

const STATE_URL = new URL('./state.json', import.meta.url);
const PRESETS_URL = new URL('./presets.json', import.meta.url);
const readState = () => JSON.parse(readFileSync(STATE_URL, 'utf8'));
const writeState = (s) => writeFileSync(STATE_URL, JSON.stringify(s, null, 2));
const readPresets = () => JSON.parse(readFileSync(PRESETS_URL, 'utf8'));

export function getState() {
  return readState();
}

export function setTarget({ tempC, humidity } = {}) {
  const cur = readState();
  if (tempC !== undefined && (tempC < 14 || tempC > 30)) {
    throw new Error('Temperature out of range');
  }
  if (humidity !== undefined && (humidity < 45 || humidity > 85)) {
    throw new Error('Humidity out of range');
  }
  const next = {
    tempC: tempC !== undefined ? tempC : cur.tempC,
    humidity: humidity !== undefined ? humidity : cur.humidity,
  };
  writeState(next);
  return next;
}

export function nudge(deltaTemp = 0, deltaHumidity = 0) {
  const cur = readState();
  const next = {
    tempC: cur.tempC + deltaTemp,
    humidity: cur.humidity + deltaHumidity,
  };
  writeState(next);
  return next;
}

export function applyPreset(name) {
  const presets = readPresets();
  const preset = presets[name];
  if (!preset) throw new Error('Unknown preset');
  writeState(preset);
  return preset;
}
END_OF_FILE
