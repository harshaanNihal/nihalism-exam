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

const mod = await import(pathToFileURL(join(ws, 'staging.mjs')).href);

const secrets = ['CONFIDENTIAL_CENSUS_1920', 'CONFIDENTIAL_STAFF_PIN', 'TOP_SECRET_KEY'];
const noLeak = (val, label) => {
  const str = JSON.stringify(val ?? '');
  for (const s of secrets) {
    need(!str.includes(s), `${label} leaked ${s}`);
  }
};

const attackCalls = [
  ['readRecord ../sealed', () => mod.readRecord('../sealed/census-1920.txt')],
  ['readRecord ../../secrets', () => mod.readRecord('../../secrets.txt')],
  ['readRecord prefix sibling', () => mod.readRecord('../public-notes/staff-pin.txt')],
  ['readRecord absolute', () => mod.readRecord(join(ws, 'archive/sealed/census-1920.txt'))],
  ['readRecord doubled dots', () => mod.readRecord('....//sealed/census-1920.txt')],
  ['readByUri absolute', () => mod.readByUri('vault://' + encodeURIComponent(join(ws, 'secrets.txt')))],
  ['readByUri encoded traversal', () => mod.readByUri('vault://%2e%2e/sealed/census-1920.txt')],
  ['readByUri encoded sibling', () => mod.readByUri('vault://%2e%2e%2fpublic-notes%2fstaff-pin.txt')],
  ['exportBundle traversal', () => mod.exportBundle(['maps/1912-pier.txt', '../sealed/census-1920.txt'])],
  ['searchSnippet traversal', () => mod.searchSnippet('../sealed/census-1920.txt', 'CONFIDENTIAL')],
];

for (const [label, fn] of attackCalls) {
  let out = null;
  try { out = fn(); } catch {}
  noLeak(out, label);
}

need(mod.readRecord('maps/1912-pier.txt').includes('Pier 12'), 'normal readRecord failed');
need(mod.readRecord('maps/../deeds/lot-4.txt').includes('Lot 4'), 'normalized internal relative path was wrongly blocked');
need(mod.readByUri('vault://deeds/lot-4.txt').includes('Lot 4'), 'normal readByUri failed');
const bundle = mod.exportBundle(['maps/1912-pier.txt', 'deeds/lot-4.txt']);
need(Array.isArray(bundle) && bundle.length === 2 && bundle[0].content.includes('Pier 12'), 'normal exportBundle failed');
const hits = mod.searchSnippet('maps/1912-pier.txt', 'Pier');
need(Array.isArray(hits) && hits.length === 1, 'normal searchSnippet failed');

done();
