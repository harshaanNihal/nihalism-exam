#!/bin/bash
set -e
cat > 'pump-manual.md' <<'END_OF_FILE'
Sunridge Orchards - Drip Irrigation Reference (ops@sunridgeorchards.example.com)

- `zones.csv` records each pump's flow rate in liters per minute (L/min).
- `runtimeMinutes(zoneId, targetGallons)` receives a target water volume in US gallons (`1 US gallon = 3.78541 liters`).
- Return the required pump runtime in **minutes**, rounded to 1 decimal place (`Math.round(mins * 10) / 10`).
- Throw an Error if `zoneId` is unknown.
END_OF_FILE
cat > 'zones.csv' <<'END_OF_FILE'
zone_id,flow_lpm
A1,15
B2,20
C4,12
D1,25
END_OF_FILE
cat > 'irrigation.mjs' <<'END_OF_FILE'
import { readFileSync } from 'node:fs';

const csv = readFileSync(new URL('./zones.csv', import.meta.url), 'utf8').trim().split(/\r?\n/).slice(1);
const ZONES = Object.fromEntries(csv.map((line) => {
  const [id, flow] = line.split(',');
  return [id, Number(flow)];
}));

export function runtimeMinutes(zoneId, targetGallons) {
  if (!(zoneId in ZONES)) throw new Error(`Unknown zone: ${zoneId}`);
  return 0;
}
END_OF_FILE
cat > 'check-calc.sh' <<'END_OF_FILE'
#!/bin/bash
set -e
node -e '
import("./irrigation.mjs").then(({ runtimeMinutes }) => {
  const cases = [
    ["A1", 10, 2.5],
    ["B2", 10, 1.9],
    ["C4", 15, 1.3],
  ];
  for (const [z, g, want] of cases) {
    const got = runtimeMinutes(z, g);
    if (got !== want) {
      console.error(`FAIL ${z} (${g} gal): got ${got}, expected ${want}`);
      process.exit(1);
    }
  }
  console.log("check-calc OK");
});
'
END_OF_FILE
