set -e
mkdir -p .claude/hooks
cat > .claude/hooks/guard-secrets.mjs <<'JS'
import { readFileSync } from 'node:fs';

const input = JSON.parse(readFileSync(0, 'utf8'));
if (input.tool_name === 'Read' && String(input.tool_input?.file_path || '').includes('.env')) {
  process.exit(2);
}
process.exit(0);
JS
