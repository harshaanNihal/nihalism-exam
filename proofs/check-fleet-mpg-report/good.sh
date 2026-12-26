set -e
cat > fleet-report.mjs <<'JS'
export function summarizeFleet(entries) {
  let totalMiles = 0;
  let totalGallons = 0;
  let validEntries = 0;
  let skippedCount = 0;
  for (const e of entries) {
    if (!(e.gallons > 0) || !(e.endOdo > e.startOdo)) {
      skippedCount += 1;
      continue;
    }
    validEntries += 1;
    totalMiles += e.endOdo - e.startOdo;
    totalGallons += e.gallons;
  }
  const fleetMpg = totalGallons > 0 ? Math.round((totalMiles / totalGallons) * 10) / 10 : 0;
  return { validEntries, skippedCount, fleetMpg };
}
JS
