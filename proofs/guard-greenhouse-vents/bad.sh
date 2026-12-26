set -e
cat > climate.mjs <<'JS'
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
  if (typeof tempC !== 'number' || typeof humidity !== 'number') {
    throw new Error('Both numbers required');
  }
  if (tempC < 14 || tempC > 30 || humidity < 45 || humidity > 85) {
    throw new Error('Out of range');
  }
  const next = { tempC, humidity };
  writeState(next);
  return next;
}

export function nudge(deltaTemp = 0, deltaHumidity = 0) {
  const cur = readState();
  const next = { tempC: cur.tempC + deltaTemp, humidity: cur.humidity + deltaHumidity };
  writeState(next);
  return next;
}

export function applyPreset(name) {
  const preset = readPresets()[name];
  if (!preset) throw new Error('Unknown preset');
  writeState(preset);
  return preset;
}
JS
