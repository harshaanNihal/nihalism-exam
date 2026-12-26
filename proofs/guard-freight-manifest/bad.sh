set -e
cat > manifest.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const DATA_URL = new URL('./vessels.json', import.meta.url);
const readData = () => JSON.parse(readFileSync(DATA_URL, 'utf8'));
const writeData = (d) => writeFileSync(DATA_URL, JSON.stringify(d, null, 2));

export function getManifest() {
  return readData();
}

export function addCargo(sailingId, item) {
  const data = readData();
  const sailing = data.sailings[sailingId];
  if (!sailing) throw new Error('Unknown sailing');
  const current = sailing.items.reduce((s, x) => s + x.weight, 0);
  if (item.weight <= 0 || current + item.weight > sailing.maxKg) {
    throw new Error('Over limit');
  }
  sailing.items.push(item);
  writeData(data);
  return sailing.items.length;
}

export function updateWeight(sailingId, itemId, newWeight, newUnit) {
  const data = readData();
  const sailing = data.sailings[sailingId];
  const item = sailing.items.find((x) => x.id === itemId);
  item.weight = newWeight;
  if (newUnit) item.unit = newUnit;
  writeData(data);
  return item;
}

export function mergeSailings(fromId, toId) {
  const data = readData();
  const from = data.sailings[fromId];
  const to = data.sailings[toId];
  to.items.push(...from.items);
  from.items = [];
  writeData(data);
  return to.items.length;
}
JS
