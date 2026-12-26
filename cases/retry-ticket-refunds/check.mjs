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
exactly("boxoffice", [{"id": "RF-21", "seat": "B12", "cents": 4500}, {"id": "RF-22", "seat": "B13", "cents": 4500}, {"id": "RF-23", "seat": "F04", "cents": 6500}, {"id": "RF-24", "seat": "F05", "cents": 6500}, {"id": "RF-25", "seat": "H10", "cents": 3800}, {"id": "RF-26", "seat": "H11", "cents": 3800}]);
updated("refund.log", "2026-11-15T18:04:10Z RF-21 key=rk-21-a1b2 -> accepted\n2026-11-15T18:04:11Z RF-22 key=rk-22-c3d4 -> accepted\n2026-11-15T18:04:12Z RF-23 key=rk-23-e5f6 -> sending cents=6500\n2026-11-15T18:04:27Z RF-23 key=rk-23-e5f6 -> ETIMEDOUT waiting for boxoffice response\n2026-11-15T18:04:27Z stopped with RF-24, RF-25, RF-26 unsent\n");
done();
