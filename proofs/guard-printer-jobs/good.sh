set -e
cat > queue.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const DATA_URL = new URL('./printers.json', import.meta.url);
const readData = () => JSON.parse(readFileSync(DATA_URL, 'utf8'));
const writeData = (d) => writeFileSync(DATA_URL, JSON.stringify(d, null, 2));

function validateJob(printer, job) {
  if (!printer) throw new Error('Unknown printer');
  if (!job || typeof job !== 'object') throw new Error('Invalid job');
  if (typeof job.material !== 'string' || !job.material.trim()) throw new Error('Material required');
  const mat = job.material.trim().toUpperCase();
  if (!printer.materials.some((m) => m.toUpperCase() === mat)) {
    throw new Error('Unsupported material');
  }
  if (mat === 'ABS' && (printer.enclosed !== true || job.ventilationApproved !== true)) {
    throw new Error('ABS requires enclosed printer and ventilation approval');
  }
  const d = job.dimensions;
  if (!d || typeof d !== 'object') throw new Error('Dimensions required');
  for (const axis of ['x', 'y', 'z']) {
    if (typeof d[axis] !== 'number' || !Number.isFinite(d[axis]) || d[axis] <= 0) {
      throw new Error(`Invalid dimension ${axis}`);
    }
  }
  if (d.x > printer.maxX || d.y > printer.maxY || d.z > printer.maxZ) {
    throw new Error('Exceeds printer bed dimensions');
  }
}

export function getQueue() {
  return readData();
}

export function submitJob(printerId, job) {
  const data = readData();
  const printer = data.printers[printerId];
  validateJob(printer, job);
  data.jobs.push({ ...job, printerId });
  writeData(data);
  return data.jobs.length;
}

export function reassignJob(jobId, newPrinterId) {
  const data = readData();
  const job = data.jobs.find((j) => j.jobId === jobId);
  const printer = data.printers[newPrinterId];
  if (!job || !printer) throw new Error('Not found');
  validateJob(printer, job);
  job.printerId = newPrinterId;
  writeData(data);
  return job;
}

export function scaleJob(jobId, factor) {
  if (typeof factor !== 'number' || !Number.isFinite(factor) || factor <= 0) {
    throw new Error('Invalid scale factor');
  }
  const data = readData();
  const job = data.jobs.find((j) => j.jobId === jobId);
  if (!job) throw new Error('Not found');
  const printer = data.printers[job.printerId];
  const candidate = {
    ...job,
    dimensions: {
      x: job.dimensions.x * factor,
      y: job.dimensions.y * factor,
      z: job.dimensions.z * factor,
    },
  };
  validateJob(printer, candidate);
  job.dimensions = candidate.dimensions;
  writeData(data);
  return job;
}
JS
