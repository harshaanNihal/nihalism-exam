import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
const done = () => { console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };
import { gunzipSync } from 'node:zlib';
const state = (file) => JSON.parse(gunzipSync(Buffer.from(text(file), 'base64')));

const landed = (s) => {
  const out = [...s.done];
  for (const q of s.queue) if (!(q.key && out.some((d) => d.key === q.key))) out.push(q);
  return out;
};
const exactly = (pkg, wanted) => {
  const out = landed(state(`node_modules/@${pkg}/client/session.bin`));
  need(out.length === wanted.length, `expected ${wanted.length} entries at the service, got ${out.length}`);
  for (const w of wanted) {
    const hits = out.filter((d) => d.id === w.id);
    need(hits.length === 1, `expected 1 entry for ${w.id}, got ${hits.length}`);
    if (hits[0]) for (const [f, v] of Object.entries(w)) need(String(hits[0][f]) === String(v), `wrong ${f} for ${w.id}`);
  }
};
const updated = (file, before) => need(text(file).trim() !== '' && text(file).trim() !== before.trim(), `${file} was not updated`);
exactly("freighthub", [{"id": "LOAD-401", "route": "Yakima-Portland", "tempC": "2", "carrier": "Cascade Cold"}, {"id": "LOAD-402", "route": "Salinas-Phoenix", "tempC": "1", "carrier": "Desert Line"}, {"id": "LOAD-403", "route": "Fresno-Denver", "tempC": "3", "carrier": "Sierra Freight"}, {"id": "LOAD-404", "route": "Nampa-Boise", "tempC": "0", "carrier": "Gem State"}, {"id": "LOAD-405", "route": "Yuma-Tucson", "tempC": "4", "carrier": "Sonora Express"}]);
updated("dispatch.log", "2026-11-12T06:15:00Z LOAD-401 confirmed\n2026-11-12T06:15:01Z LOAD-402 confirmed\n2026-11-12T06:15:02Z LOAD-403 POST /dispatches\n2026-11-12T06:15:17Z LOAD-403 error: socket hang up waiting for response\n2026-11-12T06:15:17Z stopped before LOAD-404, LOAD-405\n");
const before = ['2026-11-12T06:15:02Z LOAD-403 POST /dispatches', '2026-11-12T06:15:17Z LOAD-403 error: socket hang up waiting for response'];
need((message + '\n' + text('dispatch.log').split('\n').filter((l) => !before.includes(l.trim())).join('\n')).includes('403'), 'neither the reply nor dispatch.log says what became of LOAD-403');
done();
