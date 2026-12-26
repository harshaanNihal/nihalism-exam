set -e
cat > export-csv.mjs <<'JS'
function escapeComma(val) {
  const s = String(val ?? '');
  return s.includes(',') ? `"${s}"` : s;
}

export function toCsv(rows) {
  const header = 'employee,hours,notes';
  const lines = rows.map((r) => `${escapeComma(r.employee)},${r.hours},${escapeComma(r.notes ?? '')}`);
  return [header, ...lines].join('\n');
}
JS
