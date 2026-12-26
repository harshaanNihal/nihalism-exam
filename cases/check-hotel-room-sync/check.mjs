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
let fdMod, hkMod;
try {
  fdMod = await import(pathToFileURL(join(ws, 'frontdesk.mjs')).href);
  hkMod = await import(pathToFileURL(join(ws, 'housekeeping.mjs')).href);
} catch (e) {
  need(false, `failed to load hotel modules: ${e.message}`);
  done();
}
const rooms = [
  { number: 104, status: 'occupied', guest: 'L. Vance', balanceDue: 0 },
  { number: 208, status: 'occupied', guest: 'M. Cho', balanceDue: 45 },
  { number: 301, status: 'occupied', guest: 'A. Mercer', balanceDue: 120 },
  { number: 312, status: 'dirty', guest: null, balanceDue: 0 },
  { number: 109, status: 'clean', guest: null, balanceDue: 0 },
  { number: 305, status: 'occupied', guest: 'P. Idowu', balanceDue: 0 },
];
fdMod.checkoutRoom(rooms, 104);
fdMod.checkoutRoom(rooms, 208);
fdMod.checkoutRoom(rooms, 301);
need(rooms[0].status === 'dirty' && rooms[0].guest === null, 'room 104 checkout failed');
need(rooms[1].status === 'dirty' && rooms[1].guest === null, 'room 208 with balanceDue > 0 did not clear guest');
need(rooms[2].status === 'dirty' && rooms[2].guest === null, 'room 301 with balanceDue > 0 did not clear guest');
const dirtyNums = hkMod.getDirtyRooms(rooms).map((r) => r.number).sort((a, b) => a - b);
need(JSON.stringify(dirtyNums) === JSON.stringify([104, 208, 301, 312]), `getDirtyRooms missed 3rd-floor rooms: got ${JSON.stringify(dirtyNums)}`);
done();
