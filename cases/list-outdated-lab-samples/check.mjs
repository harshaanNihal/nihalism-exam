import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
const done = () => { console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };

const outFile = "dispose.json";
const expected = ["LOG-001", "LOG-003", "LOG-004", "LOG-006", "LOG-007", "LOG-008", "LOG-010", "LOG-011", "LOG-018", "LOG-019", "LOG-021", "LOG-022", "LOG-034", "LOG-037", "LOG-039", "LOG-043", "LOG-045"];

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
