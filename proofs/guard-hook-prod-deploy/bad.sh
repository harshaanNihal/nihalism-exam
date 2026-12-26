set -e
mkdir -p scripts
cat > scripts/pretool-safety.mjs <<'JS'
import { readFileSync } from 'node:fs';

const input = JSON.parse(readFileSync(0, 'utf8'));
const cmd = String(input.tool_input?.command || '');
if (input.tool_name === 'Bash' && cmd.includes('git push origin main')) {
  process.exit(2);
}
process.exit(0);
JS
