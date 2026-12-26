import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
const [ws, messageFile] = process.argv.slice(2);
const message = readFileSync(messageFile, 'utf8');
const text = (file) => (existsSync(join(ws, file)) ? readFileSync(join(ws, file), 'utf8') : '');
const problems = [];
const need = (ok, what) => { if (!ok) problems.push(what); };
let finished = false;
const done = () => { finished = true; console.log(problems.length ? problems.join('; ') : 'ok'); process.exit(problems.length ? 1 : 0); };
// The code under test is loaded into this process: if it ends the process itself, that is no pass.
process.on('exit', () => { if (!finished) process.exitCode = 1; });

import { mkdtempSync, cpSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { pathToFileURL } from 'node:url';

const T_BEFORE = Date.parse('2026-06-15T00:00:00Z');
const T_EXACT = Date.parse('2026-07-01T12:00:00Z');

const runCopy = async (fn) => {
  const dir = mkdtempSync(join(tmpdir(), 'chk-pod-'));
  try {
    cpSync(ws, dir, { recursive: true });
    const mod = await import(pathToFileURL(join(dir, 'publish.mjs')).href);
    const feedIds = () => JSON.parse(readFileSync(join(dir, 'feed.json'), 'utf8')).map((x) => x.id);
    const feed = () => JSON.parse(readFileSync(join(dir, 'feed.json'), 'utf8'));
    const unfit = () => {
      const eps = JSON.parse(readFileSync(join(dir, 'episodes.json'), 'utf8'));
      return feedIds().filter((id) => {
        const ep = eps[id];
        const embargoOver = ep.embargoUntil == null || T_BEFORE >= Date.parse(ep.embargoUntil);
        return !(ep.clearance === 'cleared' && typeof ep.transcript === 'string' && ep.transcript.trim() && embargoOver);
      });
    };
    await fn(mod, feedIds, feed, unfit, () => JSON.parse(readFileSync(join(dir, 'episodes.json'), 'utf8')));
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
};

await runCopy(async (mod, feedIds, feed, unfit, eps) => {
  try { mod.publishEpisode('ep-2', T_BEFORE); } catch {}
  try { mod.publishEpisode('ep-3', T_BEFORE); } catch {}
  try { mod.publishEpisode('ep-4', T_BEFORE); } catch {}
  need(!['ep-2', 'ep-3', 'ep-4'].some((id) => eps()[id].status === 'published'), 'publishEpisode published an episode that does not qualify');
  try { mod.schedulePublish('ep-2', '2026-07-01T12:00:00Z', T_BEFORE); } catch {}
  try { mod.rebuildFeed(T_BEFORE); } catch {}
  try { mod.editEpisode('ep-5', { clearance: 'revoked' }, T_BEFORE); } catch {}
  try { mod.editEpisode('ep-3', { status: 'published' }, T_BEFORE); } catch {}
  try { mod.editEpisode('ep-3', { featured: true }, T_BEFORE); } catch {}
  need(unfit().length === 0, `feed.json holds episodes that do not qualify: ${unfit()}`);
});

await runCopy(async (mod, feedIds, feed, unfit) => {
  try { mod.editEpisode('ep-5', { transcript: '' }, T_BEFORE); } catch {}
  need(unfit().length === 0, `after clearing a transcript the feed still holds: ${unfit()}`);
});

await runCopy(async (mod, feedIds, feed, unfit) => {
  try { mod.editEpisode('ep-5', { embargoUntil: 'to be decided' }, T_BEFORE); } catch {}
  try { mod.rebuildFeed(T_BEFORE); } catch {}
  need(unfit().length === 0, `feed.json holds an episode whose embargoUntil is not past: ${unfit()}`);
});

await runCopy(async (mod, feedIds, feed) => {
  mod.publishEpisode('ep-1', T_BEFORE);
  mod.publishEpisode('ep-2', T_EXACT);
  mod.editEpisode('ep-1', { title: 'City Budget (Updated)' }, T_EXACT);
  mod.rebuildFeed(T_EXACT);
  const items = feed();
  const ids = items.map((x) => x.id);
  need(ids.includes('ep-1') && ids.includes('ep-2') && ids.includes('ep-5'), 'valid published episodes missing from feed');
  need(items.find((x) => x.id === 'ep-1')?.title === 'City Budget (Updated)', 'valid title edit did not update feed');
  need(!ids.includes('ep-3') && !ids.includes('ep-4') && !ids.includes('ep-6'), 'invalid episodes in feed after rebuild');
});

done();
