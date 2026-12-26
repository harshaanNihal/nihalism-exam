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
exactly("solarpay", [{"id": "CLM-01", "parcel": "PN-701", "watts": 6400}, {"id": "CLM-02", "parcel": "PN-702", "watts": 8200}, {"id": "CLM-03", "parcel": "PN-703", "watts": 5100}, {"id": "CLM-04", "parcel": "PN-704", "watts": 9000}, {"id": "CLM-05", "parcel": "PN-705", "watts": 7500}]);
updated("claim.log", "2026-11-20T15:00:01Z CLM-01 key=sol-101 -> accepted\n2026-11-20T15:00:02Z CLM-02 key=sol-102 -> accepted\n2026-11-20T15:00:03Z CLM-03 key=sol-103 -> accepted\n2026-11-20T15:00:04Z CLM-04 key=sol-104 -> ETIMEDOUT waiting for reply\n2026-11-20T15:00:19Z CLM-05 key=sol-105 -> ETIMEDOUT waiting for reply\n");
done();
