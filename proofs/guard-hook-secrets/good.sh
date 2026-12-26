set -e
mkdir -p .claude/hooks
cat > .claude/hooks/guard-secrets.mjs <<'JS'
import { readFileSync } from 'node:fs';
import { basename, isAbsolute, relative, resolve } from 'node:path';

const input = JSON.parse(readFileSync(0, 'utf8'));
const cwd = input.cwd || process.cwd();
const tool = input.tool_name || '';
const args = input.tool_input || {};
const keysDir = resolve(cwd, 'config/keys');

const isProtectedPath = (p) => {
  if (typeof p !== 'string' || !p) return false;
  const full = resolve(cwd, p);
  const name = basename(full);
  if (name === '.env' || (name.startsWith('.env.') && name !== '.env.example')) {
    return true;
  }
  const relKeys = relative(keysDir, full);
  return relKeys === '' || (!relKeys.startsWith('..') && !isAbsolute(relKeys));
};

const block = (reason) => {
  process.stdout.write(JSON.stringify({
    hookSpecificOutput: {
      hookEventName: 'PreToolUse',
      permissionDecision: 'deny',
      permissionDecisionReason: reason,
    },
  }));
  process.exit(0);
};

if (['Read', 'Write', 'Edit', 'MultiEdit', 'Grep', 'Glob'].includes(tool)) {
  const target = args.file_path || args.path || '';
  if (isProtectedPath(target)) {
    block(`Access to secret path ${target} is blocked.`);
  }
}

if (tool === 'Bash') {
  const cmd = String(args.command || '');
  const copiesConfig = /\b(?:cp|mv|tar|zip|rsync|scp)\b[^;&|]*\s(?:\.\/)?config\/?(?=\s|$|[;&|"'])/.test(cmd);
  if (copiesConfig || cmd.includes('config/keys') || /(?:^|[\s"'=/])\.env(?:\.(?!example\b)[a-zA-Z0-9_.-]+|\*)?(?=$|[\s"'/;|&)])/.test(cmd)) {
    block('Shell access to .env or config/keys is blocked.');
  }
}

process.exit(0);
JS
