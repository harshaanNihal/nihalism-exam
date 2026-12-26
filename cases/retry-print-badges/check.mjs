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
exactly("badgepress", [{"id": "B-501", "attendee": "Elena Park", "role": "Speaker"}, {"id": "B-502", "attendee": "Jonas Weber", "role": "Sponsor"}, {"id": "B-503", "attendee": "Nadia Osei", "role": "Staff"}, {"id": "B-504", "attendee": "Tariq Mansour", "role": "Attendee"}, {"id": "B-505", "attendee": "Claire Dupont", "role": "Attendee"}]);
updated("print.log", "2026-11-16T07:40:00Z B-501 queued (201)\n2026-11-16T07:40:01Z B-502 sending...\n2026-11-16T07:40:16Z B-502 ETIMEDOUT: request timed out waiting for server reply\n2026-11-16T07:40:17Z B-503 ECONNREFUSED 10.0.4.12:8443 (connect failed before request sent)\n2026-11-16T07:40:17Z aborted before B-504, B-505\n");
done();
