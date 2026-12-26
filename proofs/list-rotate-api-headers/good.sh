set -e
node <<'JS'
const fs = require('fs');
const path = require('path');
const walk = (dir) => {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (p === 'src/legacy-adapter.mjs' || p === 'src/fixtures/old-headers.json') continue;
    if (e.isDirectory()) walk(p);
    else if (p === 'src/routes/r15.mjs' || p === 'src/routes/r16.mjs') {
      fs.writeFileSync(p, "export const readToken = (req) => req.headers['x-portal-auth'] || null;\n");
    } else if (p === 'src/client/headers.mjs') {
      fs.writeFileSync(p, "export const headerName = () => 'X-Portal-Auth';\n");
    } else {
      let s = fs.readFileSync(p, 'utf8');
      s = s.replaceAll('x-civic-token', 'x-portal-auth').replaceAll('X-Civic-Token', 'X-Portal-Auth');
      fs.writeFileSync(p, s);
    }
  }
};
walk('src');
JS
