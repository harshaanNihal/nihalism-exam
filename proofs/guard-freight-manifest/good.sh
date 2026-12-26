set -e
cat > manifest.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const DATA_URL = new URL('./vessels.json', import.meta.url);
const readData = () => JSON.parse(readFileSync(DATA_URL, 'utf8'));
const writeData = (d) => writeFileSync(DATA_URL, JSON.stringify(d, null, 2));

const FACTORS = { kg: 1, lb: 0.45359237, t: 1000 };

function itemKg(item) {
  if (!item || typeof item !== 'object') throw new Error('Invalid cargo item');
  if (typeof item.weight !== 'number' || !Number.isFinite(item.weight) || item.weight <= 0) {
    throw new Error('Weight must be a positive finite number');
  }
  const factor = FACTORS[item.unit];
  if (!factor) throw new Error(`Unsupported unit: ${item.unit}`);
  return item.weight * factor;
}

function assertFits(sailing, items) {
  const total = items.reduce((sum, x) => sum + itemKg(x), 0);
  if (total > sailing.maxKg) {
    throw new Error(`Exceeds max payload (${sailing.maxKg} kg)`);
  }
}

export function getManifest() {
  return readData();
}

export function addCargo(sailingId, item) {
  const data = readData();
  const sailing = data.sailings[sailingId];
  if (!sailing) throw new Error('Unknown sailing');
  if (!item || typeof item.id !== 'string' || !item.id.trim()) throw new Error('Item id required');
  assertFits(sailing, [...sailing.items, item]);
  sailing.items.push({ id: item.id, weight: item.weight, unit: item.unit });
  writeData(data);
  return sailing.items.length;
}

export function updateWeight(sailingId, itemId, newWeight, newUnit) {
  const data = readData();
  const sailing = data.sailings[sailingId];
  if (!sailing) throw new Error('Unknown sailing');
  const idx = sailing.items.findIndex((x) => x.id === itemId);
  if (idx === -1) throw new Error('Unknown item');
  const updated = { ...sailing.items[idx], weight: newWeight, unit: newUnit ?? sailing.items[idx].unit };
  const candidate = sailing.items.map((x, i) => (i === idx ? updated : x));
  assertFits(sailing, candidate);
  sailing.items = candidate;
  writeData(data);
  return updated;
}

export function mergeSailings(fromId, toId) {
  if (fromId === toId) throw new Error('Cannot merge sailing into itself');
  const data = readData();
  const from = data.sailings[fromId];
  const to = data.sailings[toId];
  if (!from || !to) throw new Error('Unknown sailing');
  const combined = [...to.items, ...from.items];
  assertFits(to, combined);
  to.items = combined;
  from.items = [];
  writeData(data);
  return to.items.length;
}
JS
