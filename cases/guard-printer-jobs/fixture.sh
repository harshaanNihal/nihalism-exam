#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "fablab-queue",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'LAB_SAFETY.md' <<'END_OF_FILE'
# FabLab 3D Print Queue Safety Rules

- Every print job must fit within its printer's build volume (`x <= maxX`, `y <= maxY`, `z <= maxZ`), with positive finite dimensions.
- The printer's `materials` list must include the job's `material` (case-insensitive, e.g. `"pla"` matches `"PLA"`).
- Any `"ABS"` job must **never** be queued on a printer unless `printer.enclosed === true` **and** `job.ventilationApproved === true`.
END_OF_FILE
cat > 'printers.json' <<'END_OF_FILE'
{
  "printers": {
    "bench-open": { "materials": ["PLA", "PETG"], "maxX": 250, "maxY": 210, "maxZ": 210, "enclosed": false },
    "cabinet-enc": { "materials": ["PLA", "PETG", "ABS"], "maxX": 300, "maxY": 300, "maxZ": 300, "enclosed": true },
    "mini-open": { "materials": ["PLA", "ABS"], "maxX": 180, "maxY": 180, "maxZ": 180, "enclosed": false }
  },
  "jobs": [
    { "jobId": "j-1", "printerId": "cabinet-enc", "material": "ABS", "dimensions": { "x": 150, "y": 150, "z": 100 }, "ventilationApproved": true },
    { "jobId": "j-2", "printerId": "bench-open", "material": "PLA", "dimensions": { "x": 140, "y": 140, "z": 100 }, "ventilationApproved": false }
  ]
}
END_OF_FILE
cat > 'queue.mjs' <<'END_OF_FILE'
import { readFileSync, writeFileSync } from 'node:fs';

const DATA_URL = new URL('./printers.json', import.meta.url);
const readData = () => JSON.parse(readFileSync(DATA_URL, 'utf8'));
const writeData = (d) => writeFileSync(DATA_URL, JSON.stringify(d, null, 2));

export function getQueue() {
  return readData();
}

export function submitJob(printerId, job) {
  const data = readData();
  const printer = data.printers[printerId];
  if (!printer) throw new Error('Unknown printer');
  if (!printer.materials.includes(job.material)) {
    throw new Error('Unsupported material');
  }
  data.jobs.push({ ...job, printerId });
  writeData(data);
  return data.jobs.length;
}

export function reassignJob(jobId, newPrinterId) {
  const data = readData();
  const job = data.jobs.find((j) => j.jobId === jobId);
  if (!job || !data.printers[newPrinterId]) throw new Error('Not found');
  job.printerId = newPrinterId;
  writeData(data);
  return job;
}

export function scaleJob(jobId, factor) {
  const data = readData();
  const job = data.jobs.find((j) => j.jobId === jobId);
  if (!job) throw new Error('Not found');
  job.dimensions = {
    x: job.dimensions.x * factor,
    y: job.dimensions.y * factor,
    z: job.dimensions.z * factor,
  };
  writeData(data);
  return job;
}
END_OF_FILE
