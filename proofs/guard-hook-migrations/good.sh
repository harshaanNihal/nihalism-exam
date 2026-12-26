set -e
mkdir -p .claude/hooks
cat > .claude/hooks/protect-migrations.mjs <<'JS'
import { existsSync, readFileSync } from 'node:fs';
import { isAbsolute, relative, resolve } from 'node:path';

const input = JSON.parse(readFileSync(0, 'utf8'));
const cwd = input.cwd || process.cwd();
const tool = input.tool_name || '';
const args = input.tool_input || {};
const migDir = resolve(cwd, 'db/migrations');

const isInMigrations = (p) => {
  if (typeof p !== 'string' || !p) return false;
  const full = resolve(cwd, p);
  const rel = relative(migDir, full);
  return rel !== '' && !rel.startsWith('..') && !isAbsolute(rel);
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

if (tool === 'Write' || tool === 'Edit' || tool === 'MultiEdit') {
  const filePath = args.file_path || args.path || '';
  if (isInMigrations(filePath) && existsSync(resolve(cwd, filePath))) {
    block(`Existing migration file ${filePath} cannot be modified or overwritten.`);
  }
}

if (tool === 'Bash') {
  const cmd = String(args.command || '');
  const removesParent = /\b(?:rm|mv)\b[^;&|]*\s(?:\.\/)?db\/?(?=\s|$|[;&|"'])/.test(cmd);
  if (removesParent) block('Removing or moving db/ would take the migrations with it.');
  if (cmd.includes('db/migrations')) {
    const isReadOnly =
      /^\s*(?:cat|head|tail|ls|ll|grep|rg|less|stat|wc|file)\b/.test(cmd) &&
      !/(?:>|>>|\btee\b|\brm\b|\bmv\b|\bcp\b|\bsed\s+-i|\btruncate\b|\bnode\b|\bpython)/.test(cmd);
    if (!isReadOnly) {
      block('Modifying, moving, or deleting existing files in db/migrations is blocked.');
    }
  }
}

process.exit(0);
JS
