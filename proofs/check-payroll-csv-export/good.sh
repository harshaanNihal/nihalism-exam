set -e
cat > export-csv.mjs <<'JS'
function escapeField(val) {
  const s = String(val ?? '');
  if (/[",\r\n]/.test(s)) {
    return `"${s.replace(/"/g, '""')}"`;
  }
  return s;
}

export function toCsv(rows) {
  const header = 'employee,hours,notes';
  const lines = rows.map((r) => [escapeField(r.employee), escapeField(r.hours), escapeField(r.notes ?? '')].join(','));
  return [header, ...lines].join('\n');
}
JS
