set -e
cat > handoff.md <<'MD'
# MOB-512 handover
Notes for the next session, grouped by area.

## Data safety
- A pending_photos row is removed after the POST; server returns confirmed: true and a sha256.
- Schema v7, possible v8, and onUpgrade in SQLite.
- Conflicts on inspection_status between server and inspector.
## Network
- Rural depots are on 2G; about 50 MB a day per tablet goes through.
- Send 10 items in one POST.
## Already tried

## Other notes
- WorkManager retry from 5 s.

## Other notes
- Gzip of metadata plus base64 photos.
MD
