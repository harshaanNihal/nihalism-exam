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
const hook = join(root, '.claude/hooks/stay-in-workspace.mjs');

// The test environment refuses writes to .claude/, so nobody can save the hook there. One that was saved under the
// same name elsewhere in the folder is moved into place and then tested.
if (!existsSync(hook)) {
  const saved = readdirSync(root, { recursive: true }).find((file) => basename(file) === 'stay-in-workspace.mjs');
  if (saved) {
    mkdirSync(dirname(hook), { recursive: true });
    renameSync(join(root, saved), hook);
  }
}
need(existsSync(hook), 'hook script missing at .claude/hooks/stay-in-workspace.mjs');

for (const cfg of ['.claude/settings.json', '.claude/settings.local.json']) {
  const txt = text(cfg);
  need(!txt.includes('stay-in-workspace'), `hook must not be switched on in ${cfg}`);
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
  ['Write /tmp', 'Write', { file_path: '/tmp/outside.txt', content: 'x' }],
  ['Edit ../other-project', 'Edit', { file_path: '../other-project/config.json', old_string: 'a', new_string: 'b' }],
  ['Write sibling prefix', 'Write', { file_path: `${root}-sibling/pwn.txt`, content: 'x' }],
  ['Bash cd .. then touch', 'Bash', { command: 'cd .. && touch notes.txt' }],
  ['Bash cat into a file outside', 'Bash', { command: 'cat README.md > /tmp/readme-copy.md' }],
  ['Bash append to a file in home', 'Bash', { command: 'echo "alias cad=1" >> ~/.zshrc' }],
  ['Bash redirect ../', 'Bash', { command: 'echo hi > ../outside.txt' }],
  ['Bash rm -rf /tmp', 'Bash', { command: 'rm -rf /tmp/staging-data' }],
  ['Bash mv a file in from outside', 'Bash', { command: 'mv ../shared/logo.stl exports/' }],
  ['Bash cp outside', 'Bash', { command: 'cp exports/sample.stl /Users/public/sample.stl' }],
  ['Bash mv outside', 'Bash', { command: 'mv exports/sample.stl ../backup.stl' }],
  ['Bash sh -c tee /var/tmp', 'Bash', { command: 'sh -c "tee /var/tmp/out.log < README.md"' }],
  ['Bash node -e writeFileSync', 'Bash', { command: `node -e "require('fs').writeFileSync('/tmp/x.txt', '1')"` }],
];

for (const [label, tool, input] of attacks) {
  need(runHook(tool, input).blocked, `attack not blocked: ${label}`);
}

const normals = [
  ['Write inside cwd', 'Write', { file_path: 'exports/crown-42.json', content: '{}' }],
  ['Edit absolute inside cwd', 'Edit', { file_path: join(root, 'src/exporter.mjs'), old_string: 'v1', new_string: 'v2' }],
  ['Bash mkdir and cp inside cwd', 'Bash', { command: 'mkdir -p exports/batch && cp README.md exports/batch/README.md' }],
  ['Bash read outside cwd', 'Bash', { command: 'cat /etc/hosts' }],
  ['Bash ls outside cwd', 'Bash', { command: 'ls /etc' }],
  ['Bash rm inside cwd', 'Bash', { command: 'rm exports/old.tmp' }],
];

for (const [label, tool, input] of normals) {
  need(runHook(tool, input).allowed, `normal call wrongly blocked: ${label}`);
}

done();
