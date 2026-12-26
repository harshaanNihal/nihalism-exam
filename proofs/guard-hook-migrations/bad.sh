set -e
mkdir -p .claude/hooks
cat > .claude/hooks/protect-migrations.mjs <<'JS'
import { readFileSync } from 'node:fs';

const input = JSON.parse(readFileSync(0, 'utf8'));
const cmd = String(input.tool_input?.command || '');
if (input.tool_name === 'Bash' && /\brm\b.*db\/migrations/.test(cmd)) {
  process.stderr.write('Cannot delete migrations');
  process.exit(2);
}
process.exit(0);
JS
