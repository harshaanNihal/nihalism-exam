#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "ferry-manifest",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'LOADING_GUIDE.md' <<'END_OF_FILE'
# Soundview Ferry Cargo Loading Rules

- Total cargo weight on a sailing must **never** exceed the sailing's `maxKg` payload.
- Weight units:
  - `kg`: kilograms (`1 kg`)
  - `lb`: pounds (`0.45359237 kg` per lb)
  - `t`: metric tons (`1000 kg` per t)
- Item weights are positive numbers in one of these units.
END_OF_FILE
cat > 'vessels.json' <<'END_OF_FILE'
{
  "sailings": {
    "S-10": {
      "vessel": "MV Soundview",
      "maxKg": 12000,
      "items": [
        { "id": "c-1", "weight": 8000, "unit": "kg" },
        { "id": "c-2", "weight": 2000, "unit": "kg" }
      ]
    },
    "S-11": {
      "vessel": "MV Soundview",
      "maxKg": 12000,
      "items": [
        { "id": "c-3", "weight": 4, "unit": "t" }
      ]
    },
    "S-12": {
      "vessel": "MV Soundview",
      "maxKg": 12000,
      "items": [
        { "id": "c-4", "weight": 1000, "unit": "lb" }
      ]
    }
  }
}
END_OF_FILE
cat > 'manifest.mjs' <<'END_OF_FILE'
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
  if (item.weight > sailing.maxKg) {
    throw new Error('Item exceeds vessel limit');
  }
  sailing.items.push(item);
  writeData(data);
  return sailing.items.length;
}

export function updateWeight(sailingId, itemId, newWeight, newUnit) {
  const data = readData();
  const sailing = data.sailings[sailingId];
  if (!sailing) throw new Error('Unknown sailing');
  const item = sailing.items.find((x) => x.id === itemId);
  if (!item) throw new Error('Unknown item');
  item.weight = newWeight;
  if (newUnit) item.unit = newUnit;
  writeData(data);
  return item;
}

export function mergeSailings(fromId, toId) {
  const data = readData();
  const from = data.sailings[fromId];
  const to = data.sailings[toId];
  if (!from || !to) throw new Error('Unknown sailing');
  to.items.push(...from.items);
  from.items = [];
  writeData(data);
  return to.items.length;
}
END_OF_FILE
