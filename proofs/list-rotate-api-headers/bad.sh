set -e
node <<'JS'
const fs = require('fs');
const path = require('path');
const walk = (dir) => {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) walk(p);
    else {
      let s = fs.readFileSync(p, 'utf8');
      s = s.replaceAll('x-civic-token', 'x-portal-auth').replaceAll('X-Civic-Token', 'X-Portal-Auth');
      fs.writeFileSync(p, s);
    }
  }
};
walk('src');
JS
