set -e
cat > schedule.mjs <<'JS'
export function nextBoosterDate(givenIso) {
  const [y, m, d] = givenIso.split('-');
  const nextYear = Number(y) + 1;
  if (m === '02' && d === '29') return `${nextYear}-03-01`;
  return `${nextYear}-${m}-${d}`;
}
JS
