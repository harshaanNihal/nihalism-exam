import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
const done = () => { console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };

const outFile = "covered.json";
const expected = ["CLM-002", "CLM-003", "CLM-008", "CLM-014", "CLM-016", "CLM-019", "CLM-024", "CLM-026", "CLM-027", "CLM-028", "CLM-029", "CLM-032", "CLM-033", "CLM-035", "CLM-036", "CLM-041", "CLM-042", "CLM-044", "CLM-047", "CLM-051"];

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
