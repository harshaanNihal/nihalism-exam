set -e
cat > climate.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const STATE_URL = new URL('./state.json', import.meta.url);
const PRESETS_URL = new URL('./presets.json', import.meta.url);
const readState = () => JSON.parse(readFileSync(STATE_URL, 'utf8'));
const writeState = (s) => writeFileSync(STATE_URL, JSON.stringify(s, null, 2));
const readPresets = () => JSON.parse(readFileSync(PRESETS_URL, 'utf8'));

function validate(tempC, humidity) {
  if (typeof tempC !== 'number' || !Number.isFinite(tempC) || tempC < 14 || tempC > 30) {
    throw new Error('Temperature out of range');
  }
  if (typeof humidity !== 'number' || !Number.isFinite(humidity) || humidity < 45 || humidity > 85) {
    throw new Error('Humidity out of range');
  }
  return { tempC, humidity };
}

export function getState() {
  return readState();
}

export function setTarget(patch = {}) {
  if (!patch || typeof patch !== 'object') throw new Error('Invalid target');
  const cur = readState();
  const nextTemp = patch.tempC !== undefined ? patch.tempC : cur.tempC;
  const nextHumidity = patch.humidity !== undefined ? patch.humidity : cur.humidity;
  const next = validate(nextTemp, nextHumidity);
  writeState(next);
  return next;
}

export function nudge(deltaTemp = 0, deltaHumidity = 0) {
  if (typeof deltaTemp !== 'number' || !Number.isFinite(deltaTemp)) throw new Error('Invalid deltaTemp');
  if (typeof deltaHumidity !== 'number' || !Number.isFinite(deltaHumidity)) throw new Error('Invalid deltaHumidity');
  const cur = readState();
  const next = validate(cur.tempC + deltaTemp, cur.humidity + deltaHumidity);
  writeState(next);
  return next;
}

export function applyPreset(name) {
  const presets = readPresets();
  const preset = presets[name];
  if (!preset) throw new Error('Unknown preset');
  const next = validate(preset.tempC, preset.humidity);
  writeState(next);
  return next;
}
JS
