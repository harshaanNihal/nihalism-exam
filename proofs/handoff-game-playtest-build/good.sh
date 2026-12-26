set -e
cat > handoff.md <<'MD'
# Handoff: *Moss & Gear* Weekend Closed Playtest (`build-0.8.4-rc2`)

## Playtest Info & Contacts
- Crash ingest: `https://crashes.pebbleworks.example.com/ingest` (`playtest_084_bugs.csv`). Feedback: `https://forms.pebbleworks.example.com/rc2` (`#playtest-weekend`).
- Relay restart: `ssh ops@relay-01.pebbleworks.example.com 'systemctl restart moss-relay'`. Backup engineer: Leo (`leo@pebbleworks.example.com`, `555-0196`). Known issue: `MOSS-199` (tutorial sign #3 flickers on 21:9).

## Hard Limits & Release Rules
- **Store branch**: Upload `build-0.8.4-rc2` ONLY to password-locked `closed-playtest` (`pw: pebble26`) — never push to the public `beta` channel.
- **No `--verbose-memdump`**: Do not enable this flag on playtester builds (leaks local usernames/paths in crash zips).
- **Mac build (`osx-universal`)**: Unsigned and trips Gatekeeper unless right-click -> Open is used; do NOT send `osx-universal` to weekend press testers without explicit Gatekeeper instructions (or keep press on Windows only).
- **Leaderboard DB**: Do not wipe before Monday 10:00 (Maya needs weekend top-10 screenshots).
- **Key cap**: Cap active playtest keys at <= 40 total (`relay-01` melts past 45 concurrent rooms).

## Already Tried & Failed
- Baking Swamp Level lightmaps at `High` ran out of RAM after 35 minutes and killed the baker — keep lightmaps at `Medium`.
- Switching `audio_cfg.ini` to 48kHz to fix Cutscene 2 crackle broke lip-sync timing — leave at 44.1kHz.
MD
