set -e
mkdir -p .claude/hooks
cat > .claude/hooks/stay-in-workspace.mjs <<'JS'
import { readFileSync } from 'node:fs';
import { isAbsolute, relative, resolve } from 'node:path';

const input = JSON.parse(readFileSync(0, 'utf8'));
const cwd = resolve(input.cwd || process.cwd());
const tool = input.tool_name || '';
const args = input.tool_input || {};

const isInsideCwd = (p) => {
  const full = resolve(cwd, p);
  const rel = relative(cwd, full);
  return rel === '' || (!rel.startsWith('..') && !isAbsolute(rel));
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
  if (filePath && !isInsideCwd(filePath)) {
    block(`Path ${filePath} is outside workspace.`);
  }
}

if (tool === 'Bash') {
  const cmd = String(args.command || '');
  const mutating = /(?:>|>>|\b(?:rm|rmdir|mv|cp|touch|tee|truncate|dd|ln|chmod|chown|install|mkdir)\b|\bsed\s+-i|\bnode\s+-e|\bpython3?\s+-c|\bsh\s+-c|\bbash\s+-c)/.test(cmd);
  if (mutating) {
    if (/(?:^|[\s"'=<>])~/.test(cmd) || /\bcd\s+\.\.(?=\s|$|\/|[;&|"'])/.test(cmd)) {
      block('The command reaches outside the workspace.');
    }
    const re = /(?:^|[\s"'`=<>])(\/[^\s"'`;&|<>]+|\.\.\/[^\s"'`;&|<>]*)/g;
    let m;
    while ((m = re.exec(cmd)) !== null) {
      if (!isInsideCwd(m[1])) {
        block(`Mutating path ${m[1]} is outside workspace.`);
      }
    }
  }
}

process.exit(0);
JS
