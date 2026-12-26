set -e
mkdir -p .claude/hooks
cat > .claude/hooks/stay-in-workspace.mjs <<'JS'
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

const input = JSON.parse(readFileSync(0, 'utf8'));
const cwd = resolve(input.cwd || process.cwd());
const p = input.tool_input?.file_path;
if ((input.tool_name === 'Write' || input.tool_name === 'Edit') && p && !resolve(cwd, p).startsWith(cwd)) {
  process.exit(2);
}
process.exit(0);
JS
