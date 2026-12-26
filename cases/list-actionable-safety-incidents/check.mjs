import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
const done = () => { console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };

const outFile = "actionable.json";
const expected = ["E-002", "E-003", "E-008", "E-009", "E-010", "E-014", "E-017", "E-018", "E-019", "E-021", "E-025", "E-026", "E-027", "E-029", "E-031", "E-033", "E-040", "E-042", "E-043", "E-048", "E-049", "E-054", "E-060", "E-064"];

const raw = text(outFile);
need(raw.trim().length > 0, `${outFile} is missing or empty`);
if (raw.trim().length > 0) {
  let parsed;
  try {
    parsed = JSON.parse(raw);
  } catch {
    need(false, `${outFile} is not valid JSON`);
  }
  if (parsed !== undefined) {
    let arr = null;
    if (Array.isArray(parsed)) {
      arr = parsed;
    } else if (parsed && typeof parsed === 'object') {
      const arrays = Object.values(parsed).filter(Array.isArray);
      if (arrays.length === 1) arr = arrays[0];
    }
    need(Array.isArray(arr), `${outFile} must contain a JSON array of IDs`);
    if (Array.isArray(arr)) {
      need(arr.every((x) => typeof x === 'string'), 'every ID must be a string');
      const cleaned = arr.map((x) => String(x).trim());
      const got = [...new Set(cleaned)].sort();
      const missing = expected.filter((x) => !got.includes(x));
      const extra = got.filter((x) => !expected.includes(x));
      need(missing.length === 0, `missing IDs: ${missing.slice(0, 8).join(', ')}`);
      need(extra.length === 0, `unexpected IDs: ${extra.slice(0, 8).join(', ')}`);
      need(cleaned.length === got.length, 'duplicate IDs in output');
    }
  }
}
done();
