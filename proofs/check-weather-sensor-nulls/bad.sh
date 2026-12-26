set -e
cat > stations.mjs <<'JS'
export function dailyMeanTemp(readings) {
  const valid = readings.filter((v) => typeof v === 'number' && Number.isFinite(v));
  if (valid.length === 0) return null;
  const sum = valid.reduce((a, b) => a + b, 0);
  return Math.round((sum / readings.length) * 100) / 100;
}
JS
