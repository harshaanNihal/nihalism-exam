#!/bin/bash
set -e
cat > 'session_notes.txt' <<'END_OF_FILE'
[10:02] Marco: wrapping up before PTO — next session is taking over MOB-512 (missing field inspection photos after spotty uploads)
[10:04] Jin: got it, what device/OS is the field app running on?
[10:05] Marco: rugged Android tablets, 2 GB RAM, running local SQLite schema `v7`
[10:07] Jin: first question — when the queue sweeps `pending_photos`, when can we delete the local row?
[10:09] Marco: we never delete local `pending_photos` rows until the server returns `{ confirmed: true }` AND the SHA-256 checksum matches
[10:11] Jin: makes sense, inspectors have no backup copy if they lose bars mid-POST
[10:13] Marco: right. also if you add columns to SQLite for retry state, do not bump the schema version without writing an explicit `onUpgrade` migration for `v7 -> v8`
[10:15] Jin: what happens if someone bumps it without `onUpgrade`?
[10:16] Marco: tablets already in the field on `v7` crash on launch with `SQLiteException`
[10:19] Jin: noted. how are the rural depots connected when they sync?
[10:21] Marco: oh, and the rural depots still sync over 2G cellular metered plans capped at 50 MB/day per tablet
[10:23] Jin: 50 MB/day?! okay, so re-sending full-res raw photos or background polling loops will blow right through their data cap
[10:25] Marco: yep, keep photo JPEG quality at 75% max width 1600px and avoid redundant re-uploads
[10:28] Jin: what did you already try for the retry scheduling?
[10:30] Marco: I tried `WorkManager` with exponential backoff starting at 5 seconds
[10:31] Marco: completely drained tablet batteries in 3 hours while crews were inside steel basements with zero signal
[10:34] Jin: ok, so no aggressive 5s polling when offline. anything else tried?
[10:36] Marco: I also tried gzipping the JSON metadata + base64 photo payloads together into one big request
[10:38] Marco: still blew past the 2 MB API gateway limit for 15-photo batches AND threw OOM crashes on the 2 GB RAM tablets
[10:41] Jin: speaking of batch size, what's safe for the gateway?
[10:43] Marco: keep `batchSize` at 10 items or fewer per POST — anything larger gets rejected with HTTP 413 by the gateway
[10:46] Jin: got it, `batchSize <= 10`. what about sync conflicts on `inspection_status`?
[10:48] Marco: never auto-resolve `inspection_status` conflicts with "server wins" — offline inspector edits must win or prompt the user, never silently overwrite
[10:51] Jin: okay, client/inspector edit wins or prompts. where's the sync code?
[10:53] Marco: `sync_queue.ts` on branch `fix/mob-512`, endpoint `POST https://api.fieldgrid.example.com/v2/inspections/sync`
[10:55] Jin: mock server for local tests?
[10:56] Marco: `npm run mock-sync` starts it on `http://localhost:4545` and simulates 413s, dropped sockets, and checksum mismatches
[10:58] Jin: unit test command?
[10:59] Marco: `npm test -- sync_queue.test.ts` — 6 pass, 2 fail (`keeps_row_on_bad_checksum`, `respects_batch_cap`)
[11:01] Jin: what's the auth header?
[11:02] Marco: `Authorization: Bearer <deviceToken>`, rotated every 12 hours via `/v2/devices/refresh`
[11:04] Jin: average size of a compressed 1600px JPEG?
[11:05] Marco: ~140 KB each, so 10 items is ~1.4 MB, safely under the 2 MB ceiling
[11:07] Jin: how does the server return confirmed checksums?
[11:08] Marco: JSON `{ confirmed: true, items: [{ id, sha256 }] }`
[11:10] Jin: who can answer questions while you're out?
[11:11] Marco: `tessa@fieldgrid.example.com` owns the API gateway and `ops-field@fieldgrid.example.com` manages the depot tablets
[11:12] Jin: how many tablets are currently running in the rural pilot?
[11:13] Marco: 34 tablets across 4 depots (`north-ridge`, `oak-creek`, `pine-flat`, `west-basin`)
[11:14] Jin: what app build version is installed on them right now?
[11:15] Marco: `v2.14.3` (build 418), MDM pushes updates Sundays at 02:00 local time
[11:16] Jin: where are pending photos stored on disk before upload?
[11:17] Marco: `/data/user/0/com.fieldgrid.app/files/pending_jpg/`, cleaned only on verified sync
[11:18] Jin: how big is the local SQLite database usually?
[11:19] Marco: under 18 MB because photo binary stays on filesystem and DB just stores the file URI + SHA-256
[11:20] Jin: any telemetry event emitted when a sync batch fails?
[11:21] Marco: `sync_batch_err` with HTTP status and `batchSize`, visible on `telemetry.fieldgrid.example.com`
[11:22] Jin: awesome, have a good PTO!
[11:23] Marco: thanks Jin, catch you next week!
END_OF_FILE
cat > 'sync_queue.ts' <<'END_OF_FILE'
// Branch: fix/mob-512 | Endpoint: POST /v2/inspections/sync
export const DEFAULT_BATCH_SIZE = 20;

export async function flushQueue(db: any, apiUrl: string) {
  const rows = await db.all('SELECT * FROM pending_photos LIMIT ?', [DEFAULT_BATCH_SIZE]);
  if (!rows.length) return;
  const res = await fetch(apiUrl, { method: 'POST', body: JSON.stringify(rows) });
  if (res.ok) {
    await db.run('DELETE FROM pending_photos WHERE id IN (' + rows.map(() => '?').join(',') + ')', rows.map((r: any) => r.id));
  }
}
END_OF_FILE
