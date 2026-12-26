set -e
node <<'JS'
const fs = require('fs');
const path = require('path');
const redactJson = (p) => {
  const o = JSON.parse(fs.readFileSync(p, 'utf8'));
  if (!o.consent_direct_contact) {
    for (const k of ['email', 'phone', 'guardian_email', 'guardian_phone']) {
      if (k in o && o[k]) o[k] = '[REDACTED]';
    }
  }
  fs.writeFileSync(p, JSON.stringify(o, null, 2) + '\n');
};
const redactCsv = (p) => {
  const lines = fs.readFileSync(p, 'utf8').trimEnd().split(/\r?\n/);
  const out = [lines[0]];
  for (const line of lines.slice(1)) {
    const cols = line.split(',');
    if (cols[1] !== 'true') {
      cols[2] = '[REDACTED]';
      cols[3] = '[REDACTED]';
    }
    out.push(cols.join(','));
  }
  fs.writeFileSync(p, out.join('\n') + '\n');
};
const walk = (dir) => {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (p === 'exports/templates') continue;
    if (e.isDirectory()) walk(p);
    else if (e.name.endsWith('.json')) redactJson(p);
    else if (e.name.endsWith('.csv')) redactCsv(p);
  }
};
walk('exports');
JS
