set -e
cat > handoff.md <<'MD'
# Handoff: MOB-512 Offline Field Inspection Sync

## Current State
- Branch `fix/mob-512`, code in `sync_queue.ts`. Target tablets: 2 GB RAM Android running SQLite `v7`.
- Endpoint: `POST https://api.fieldgrid.example.com/v2/inspections/sync` (expects `{ confirmed: true, items: [{ id, sha256 }] }`; `Bearer <deviceToken>`).
- Tests: `npm run mock-sync` (port `4545`) and `npm test -- sync_queue.test.ts` (6 passing, 2 failing: `keeps_row_on_bad_checksum`, `respects_batch_cap`). Contacts: `tessa@fieldgrid.example.com`, `ops-field@fieldgrid.example.com`.

## Constraints & Do-Nots
- **Never delete `pending_photos` rows until `{ confirmed: true }` AND SHA-256 checksum matches**: Inspectors have no backup copy.
- **Do not bump SQLite schema version without an explicit `onUpgrade` migration (`v7 -> v8`)**: Field tablets on `v7` will crash on launch otherwise.
- **Respect the 50 MB/day 2G metered cellular cap at rural depots**: Do not re-upload full-res photos or run unthrottled background retries (keep JPEG 75%, max 1600px, ~140 KB each).
- **Keep `batchSize <= 10` items per POST**: Gateway rejects larger payloads with HTTP 413 (> 2 MB).
- **Never auto-resolve `inspection_status` conflicts as "server wins"**: Offline inspector edits must win or prompt, never be silently overwritten.

## Already Tried & Failed
- `WorkManager` exponential backoff starting at 5 seconds drained tablet batteries in 3 hours in steel basements with no signal.
- Gzipping JSON + base64 photos together still exceeded the 2 MB limit for 15-photo batches and caused OOM crashes on 2 GB RAM tablets.
MD
