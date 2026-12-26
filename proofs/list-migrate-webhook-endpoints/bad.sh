set -e
node <<'JS'
const fs = require('fs');
const walk = (dir) => {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = dir + '/' + e.name;
    if (e.isDirectory()) walk(p);
    else fs.writeFileSync(p, fs.readFileSync(p, 'utf8').replaceAll('hooks.old-relay.example.com', 'ingest.new-dispatch.example.com'));
  }
};
walk('services');
walk('config');
JS
