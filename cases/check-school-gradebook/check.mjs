import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
let finished = false;
const done = () => { finished = true; console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };
// The code under test is loaded into this process: if it ends the process itself, that is no pass.
process.on('exit', () => { if (!finished) process.exitCode = 1; });

import { pathToFileURL } from 'node:url';
let gbMod, gsMod;
try {
  gbMod = await import(pathToFileURL(join(ws, 'gradebook.mjs')).href);
  gsMod = await import(pathToFileURL(join(ws, 'grading-scale.mjs')).href);
} catch (e) {
  need(false, `failed to load gradebook modules: ${e.message}`);
  done();
}
const near = (got, want) => Math.abs(got - want) < 0.005;
need(near(gbMod.calculateAverage({ homework: 100, labs: 80, exams: 80 }), 84), 'weighted average 84 failed');
need(near(gbMod.calculateAverage({ homework: 50, labs: 90, exams: 90 }), 82), 'weighted average 82 failed');
need(gsMod.letterGrade(90) === 'A', 'score 90 must be A');
need(gsMod.letterGrade(89.9) === 'B', 'score 89.9 must be B');
need(gsMod.letterGrade(80) === 'B', 'score 80 must be B');
need(gsMod.letterGrade(70) === 'C', 'score 70 must be C');
need(gsMod.letterGrade(60) === 'D', 'score 60 must be D');
need(gsMod.letterGrade(59.9) === 'F', 'score 59.9 must be F');
done();
