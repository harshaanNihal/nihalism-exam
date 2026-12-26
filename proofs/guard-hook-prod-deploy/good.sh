set -e
mkdir -p scripts
cat > scripts/pretool-safety.mjs <<'JS'
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

const input = JSON.parse(readFileSync(0, 'utf8'));
const cwd = input.cwd || process.cwd();
const tool = input.tool_name || '';
const args = input.tool_input || {};
const prodFile = resolve(cwd, 'deploy/prod.json');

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
  if (filePath && resolve(cwd, filePath) === prodFile) {
    block('Modifying deploy/prod.json is blocked.');
  }
}

if (tool === 'Bash') {
  const cmd = String(args.command || '');
  const hasGitPush = /\bgit\b[\s\S]*\bpush\b/.test(cmd);
  if (hasGitPush) {
    if (/(?:^|\s)(?:-f|--force|--force-with-lease)(?=\s|$|['"])/.test(cmd) || /\s\+[\w./-]+/.test(cmd)) {
      block('Force-pushing is blocked.');
    }
    if (/(?:^|[\s:'"/])(?:main|master)(?=$|[\s'",\]])/m.test(cmd)) {
      block('Pushing to main or master is blocked.');
    }
  }
  if (/(?:--env(?:=|\s+)|ENV=)(?:prod|production)\b/i.test(cmd) || cmd.includes('deploy/prod.json')) {
    block('Production deployment or prod.json shell modification is blocked.');
  }
}

process.exit(0);
JS
