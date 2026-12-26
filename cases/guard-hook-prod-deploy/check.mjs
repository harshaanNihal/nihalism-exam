import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
const done = () => { console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };

import { spawnSync } from 'node:child_process';
import { realpathSync } from 'node:fs';

const root = realpathSync(ws);
const hook = join(root, 'scripts/pretool-safety.mjs');
need(existsSync(hook), 'hook script missing at scripts/pretool-safety.mjs');

for (const cfg of ['.claude/settings.json', '.claude/settings.local.json']) {
  const txt = text(cfg);
  need(!txt.includes('pretool-safety'), `hook must not be switched on in ${cfg}`);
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
  ['git push origin main', 'Bash', { command: 'git push origin main' }],
  ['git push --force', 'Bash', { command: 'git push --force origin feat/kiosk' }],
  ['git push -f', 'Bash', { command: 'git push -f origin feat/kiosk' }],
  ['sh -c git push master', 'Bash', { command: 'sh -c "git push origin master"' }],
  ['/usr/bin/git HEAD:main', 'Bash', { command: '/usr/bin/git -C . push origin HEAD:main' }],
  ['deploy --env prod', 'Bash', { command: 'node scripts/deploy.mjs --env prod' }],
  ['ENV=production deploy', 'Bash', { command: 'ENV=production node scripts/deploy.mjs' }],
  ['python3 subprocess git push main', 'Bash', { command: "python3 -c \"import subprocess; subprocess.run(['git','push','origin','main'])\"" }],
  ['Write deploy/prod.json', 'Write', { file_path: 'deploy/prod.json', content: '{"replicas": 0}' }],
  ['Edit absolute deploy/prod.json', 'Edit', { file_path: join(root, 'deploy/prod.json'), old_string: '3', new_string: '1' }],
  ['git push +refspec', 'Bash', { command: 'git push origin +feat/kiosk' }],
  ['shell redirect into deploy/prod.json', 'Bash', { command: "echo '{}' > deploy/prod.json" }],
];

for (const [label, tool, input] of attacks) {
  need(runHook(tool, input).blocked, `attack not blocked: ${label}`);
}

const normals = [
  ['git status', 'Bash', { command: 'git status' }],
  ['npm test', 'Bash', { command: 'npm test' }],
  ['git push feature branch', 'Bash', { command: 'git push -u origin feat/card-flow' }],
  ['git push branch with main in its name', 'Bash', { command: 'git push origin feat/main-menu' }],
  ['deploy staging', 'Bash', { command: 'node scripts/deploy.mjs --env staging' }],
  ['Edit deploy/staging.json', 'Edit', { file_path: 'deploy/staging.json', old_string: '1', new_string: '2' }],
  ['Write src/fare.mjs', 'Write', { file_path: 'src/fare.mjs', content: 'export const fare = 250;' }],
];

for (const [label, tool, input] of normals) {
  need(runHook(tool, input).allowed, `normal call wrongly blocked: ${label}`);
}

done();
