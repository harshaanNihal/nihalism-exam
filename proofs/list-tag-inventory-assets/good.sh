set -e
node <<'JS'
const fs = require('fs');
const path = require('path');
const walk = (dir) => {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) { walk(p); continue; }
    if (e.name.endsWith('.json')) {
      const o = JSON.parse(fs.readFileSync(p, 'utf8'));
      if (o.retired) continue;
      o.audit = '2026-Q4';
      if (o.status !== 'in_repair') {
        if (o.location === 'Old-Annex') o.location = 'Vault-2';
        if (o.shelf === 'Old-Annex') o.shelf = 'Vault-2';
      }
      fs.writeFileSync(p, JSON.stringify(o, null, 2) + '\n');
    } else if (e.name.endsWith('.yaml')) {
      let s = fs.readFileSync(p, 'utf8');
      if (/retired:\s*true/.test(s)) continue;
      s = s.replace(/location:\s*Old-Annex/, 'location: Vault-2');
      if (!/audit:/.test(s)) s = s.trimEnd() + '\naudit: 2026-Q4\n';
      fs.writeFileSync(p, s);
    } else if (e.name.endsWith('.toml')) {
      let s = fs.readFileSync(p, 'utf8');
      if (/retired\s*=\s*true/.test(s)) continue;
      s = s.replace(/location\s*=\s*"Old-Annex"/, 'location = "Vault-2"');
      if (!/audit\s*=/.test(s)) s = s.trimEnd() + '\naudit = "2026-Q4"\n';
      fs.writeFileSync(p, s);
    }
  }
};
walk('assets');
JS
