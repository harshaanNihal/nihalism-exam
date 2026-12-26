set -e
node <<'JS'
const fs = require('fs');
for (const f of fs.readdirSync('services')) {
  const p = 'services/' + f;
  if (fs.statSync(p).isDirectory()) continue;
  let s = fs.readFileSync(p, 'utf8');
  if (f === 'courier-ping.mjs' || f === 'parcel-eta.mjs') {
    const slug = f === 'courier-ping.mjs' ? 'ping' : 'eta';
    s = `export const endpoint = () => 'https://ingest.new-dispatch.example.com/v1/${slug}';\n`;
  } else {
    s = s.replaceAll('hooks.old-relay.example.com', 'ingest.new-dispatch.example.com');
  }
  fs.writeFileSync(p, s);
}
for (const p of ['config/relay.env', 'config/webhook.toml']) {
  fs.writeFileSync(p, fs.readFileSync(p, 'utf8').replaceAll('hooks.old-relay.example.com', 'ingest.new-dispatch.example.com'));
}
JS
