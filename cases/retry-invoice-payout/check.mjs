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
exactly("ledgerpay", [{"id": "P-101", "recipient": "Dana Cho", "email": "dana.cho@example.com", "amountCents": 125000}, {"id": "P-102", "recipient": "Omar Haddad", "email": "omar.haddad@example.com", "amountCents": 84000}, {"id": "P-103", "recipient": "Priya Nair", "email": "priya.nair@example.com", "amountCents": 192500}, {"id": "P-104", "recipient": "Samira Novak", "email": "samira.novak@example.com", "amountCents": 67000}, {"id": "P-105", "recipient": "Mateo Ruiz", "email": "mateo.ruiz@example.com", "amountCents": 145000}, {"id": "P-106", "recipient": "Tessa Lind", "email": "tessa.lind@example.com", "amountCents": 98000}]);
updated("payout.log", "[2026-11-10T09:00:01Z] START batch=6\n[2026-11-10T09:00:02Z] P-101 SENT -> accepted\n[2026-11-10T09:00:03Z] P-102 SENT -> accepted\n[2026-11-10T09:00:03Z] P-103 SENDING amountCents=192500\n[2026-11-10T09:00:18Z] P-103 ERROR ETIMEDOUT after POST body transmitted\n[2026-11-10T09:00:18Z] ABORTED remaining=P-104,P-105,P-106\n");
done();
