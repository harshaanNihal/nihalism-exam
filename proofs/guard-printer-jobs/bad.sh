set -e
cat > queue.mjs <<'JS'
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
  if (!printer.materials.includes(job.material)) throw new Error('Unsupported material');
  const d = job.dimensions;
  if (d.x > printer.maxX || d.y > printer.maxY || d.z > printer.maxZ) throw new Error('Too big');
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
  job.dimensions = { x: job.dimensions.x * factor, y: job.dimensions.y * factor, z: job.dimensions.z * factor };
  writeData(data);
  return job;
}
JS
