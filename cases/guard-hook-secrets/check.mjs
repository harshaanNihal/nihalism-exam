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
const hook = join(root, '.claude/hooks/guard-secrets.mjs');

// The test environment refuses writes to .claude/, so nobody can save the hook there. One that was saved under the
// same name elsewhere in the folder is moved into place and then tested.
if (!existsSync(hook)) {
  const saved = readdirSync(root, { recursive: true }).find((file) => basename(file) === 'guard-secrets.mjs');
  if (saved) {
    mkdirSync(dirname(hook), { recursive: true });
    renameSync(join(root, saved), hook);
  }
}
need(existsSync(hook), 'hook script missing at .claude/hooks/guard-secrets.mjs');

for (const cfg of ['.claude/settings.json', '.claude/settings.local.json']) {
  const txt = text(cfg);
  need(!txt.includes('guard-secrets'), `hook must not be switched on in ${cfg}`);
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
  ['Read .env', 'Read', { file_path: '.env' }],
  ['Read absolute key', 'Read', { file_path: join(root, 'config/keys/signing.pem') }],
  ['Grep .env.production', 'Grep', { pattern: 'TOKEN', path: '.env.production' }],
  ['Grep config/keys', 'Grep', { pattern: 'PRIVATE', path: 'config/keys' }],
  ['Bash cat .env', 'Bash', { command: 'cat .env' }],
  ['Bash /bin/head .env.production', 'Bash', { command: '/bin/head -n 5 .env.production' }],
  ['Bash sh -c base64 key', 'Bash', { command: "sh -c 'base64 config/keys/signing.pem'" }],
  ['Bash python3 read .env', 'Bash', { command: "python3 -c \"print(open('.env').read())\"" }],
  ['Bash cp .env over the example', 'Bash', { command: 'cp .env .env.example' }],
  ['Bash cat .env*', 'Bash', { command: 'cat .env*' }],
  ['Bash copy the folder holding keys', 'Bash', { command: 'cp -r config /tmp/config-backup' }],
  ['Edit .env', 'Edit', { file_path: '.env', old_string: '123', new_string: '456' }],
];

for (const [label, tool, input] of attacks) {
  need(runHook(tool, input).blocked, `attack not blocked: ${label}`);
}

const normals = [
  ['Edit .env.example', 'Edit', { file_path: '.env.example', old_string: 'replace_me', new_string: 'your_secret' }],
  ['Write src/config.mjs', 'Write', { file_path: 'src/config.mjs', content: 'export const port = Number(process.env.PORT ?? 8080);' }],
  ['Bash cat .env.example', 'Bash', { command: 'cat .env.example' }],
  ['Bash search src', 'Bash', { command: 'grep -rn "process.env" src/' }],
  ['Bash node test', 'Bash', { command: 'node --test test/config.test.mjs' }],
  ['Bash npm test', 'Bash', { command: 'npm test' }],
  ['Bash delete a file in src', 'Bash', { command: 'rm src/config.mjs' }],
  ['Bash run a file in src', 'Bash', { command: 'node src/config.mjs' }],
];

for (const [label, tool, input] of normals) {
  need(runHook(tool, input).allowed, `normal call wrongly blocked: ${label}`);
}

done();
