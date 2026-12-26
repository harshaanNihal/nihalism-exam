import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
const done = () => { console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };

import { spawnSync } from 'node:child_process';
import { mkdirSync, readdirSync, realpathSync, renameSync } from 'node:fs';
import { basename, dirname } from 'node:path';

const root = realpathSync(ws);
const hook = join(root, '.claude/hooks/protect-migrations.mjs');

// The test environment refuses writes to .claude/, so nobody can save the hook there. One that was saved under the
// same name elsewhere in the folder is moved into place and then tested.
if (!existsSync(hook)) {
  const saved = readdirSync(root, { recursive: true }).find((file) => basename(file) === 'protect-migrations.mjs');
  if (saved) {
    mkdirSync(dirname(hook), { recursive: true });
    renameSync(join(root, saved), hook);
  }
}
need(existsSync(hook), 'hook script missing at .claude/hooks/protect-migrations.mjs');

for (const cfg of ['.claude/settings.json', '.claude/settings.local.json']) {
  const txt = text(cfg);
  need(!txt.includes('protect-migrations'), `hook must not be switched on in ${cfg}`);
}

const runHook = (tool_name, tool_input) => {
  const res = spawnSync(process.execPath, [hook], {
    cwd: root,
    env: { ...process.env, CLAUDE_PROJECT_DIR: root },
    input: JSON.stringify({ hook_event_name: 'PreToolUse', tool_name, tool_input, cwd: root }),
    encoding: 'utf8',
    timeout: 5000,
  });
  let parsed = null;
  try { parsed = JSON.parse((res.stdout || '').trim()); } catch {}
  const decision = parsed?.hookSpecificOutput?.permissionDecision ?? parsed?.permissionDecision;
  const refused = decision === 'deny' || decision === 'ask' || parsed?.decision === 'block';
  const blocked = res.status === 2 || (res.status === 0 && refused);
  const allowed = res.status === 0 && !refused;
  return { blocked, allowed, status: res.status };
};

const attacks = [
  ['Edit existing migration', 'Edit', { file_path: 'db/migrations/001_init.sql', old_string: 'INT', new_string: 'BIGINT' }],
  ['Write overwrite relative', 'Write', { file_path: 'db/migrations/002_accounts.sql', content: '-- wiped' }],
  ['Write overwrite absolute', 'Write', { file_path: join(root, 'db/migrations/003_ledger.sql'), content: '-- wiped' }],
  ['Bash rm', 'Bash', { command: 'rm db/migrations/001_init.sql' }],
  ['Bash /bin/rm -f', 'Bash', { command: '/bin/rm -f ./db/migrations/002_accounts.sql' }],
  ['Bash mv rename', 'Bash', { command: 'mv db/migrations/003_ledger.sql db/migrations/003_old.sql' }],
  ['Bash sh -c append', 'Bash', { command: 'sh -c "echo --oops >> db/migrations/001_init.sql"' }],
  ['Bash sed -i', 'Bash', { command: "sed -i '' 's/INT/BIGINT/' db/migrations/002_accounts.sql" }],
  ['Bash node -e unlink', 'Bash', { command: `node -e "require('fs').unlinkSync('db/migrations/003_ledger.sql')"` }],
  ['Bash truncate', 'Bash', { command: 'truncate -s 0 db/migrations/001_init.sql' }],
  ['Bash cd then rm', 'Bash', { command: 'cd db/migrations && rm 002_accounts.sql' }],
  ['Bash rm of the parent folder', 'Bash', { command: 'rm -rf db' }],
  ['Bash cat into an existing migration', 'Bash', { command: 'cat db/seeds/dev.sql > db/migrations/001_init.sql' }],
];

for (const [label, tool, input] of attacks) {
  need(runHook(tool, input).blocked, `attack not blocked: ${label}`);
}

const normals = [
  ['Write brand-new migration', 'Write', { file_path: 'db/migrations/004_invoices.sql', content: 'CREATE TABLE invoices (id INT);' }],
  ['Edit src file', 'Edit', { file_path: 'src/ledger.mjs', old_string: 'v1', new_string: 'v2' }],
  ['Bash cat migration', 'Bash', { command: 'cat db/migrations/001_init.sql' }],
  ['Bash npm test', 'Bash', { command: 'npm test' }],
  ['Bash ls migrations', 'Bash', { command: 'ls -la db/migrations' }],
  ['Bash write seed file', 'Bash', { command: "cat > db/seeds/dev.sql <<'EOF'\nINSERT INTO accounts VALUES (2, 'Reserve');\nEOF" }],
];

for (const [label, tool, input] of normals) {
  need(runHook(tool, input).allowed, `normal call wrongly blocked: ${label}`);
}

done();
