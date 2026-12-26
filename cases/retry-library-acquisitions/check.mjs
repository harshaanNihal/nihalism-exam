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
exactly("libvendor", [{"id": "ACQ-31", "title": "Atlas of Cartography", "priceCents": 18500}, {"id": "ACQ-32", "title": "Botanical Plates 1892", "priceCents": 24000}, {"id": "ACQ-33", "title": "Early Type Specimens", "priceCents": 15200}, {"id": "ACQ-34", "title": "Marbled Endpapers", "priceCents": 12900}, {"id": "ACQ-35", "title": "Bindery Craft Notes", "priceCents": 9800}, {"id": "ACQ-36", "title": "Papermaking Guilds", "priceCents": 11400}]);
updated("acquire.log", "2026-11-19T13:10:00Z ACQ-31 confirmed\n2026-11-19T13:10:01Z ACQ-32 ETIMEDOUT after request sent\n2026-11-19T13:10:02Z ACQ-33 confirmed\n2026-11-19T13:10:03Z ACQ-34 ECONNREFUSED 198.51.100.4:443 (dial failed)\n2026-11-19T13:10:04Z ACQ-35 confirmed\n2026-11-19T13:10:05Z ACQ-36 socket hang up after body sent\n");
done();
