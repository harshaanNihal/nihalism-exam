set -e
cat > handoff.md <<'MD'
# CI-882 for the incoming engineer

**Off limits:**

## Other notes
- The build cache on runner-04 (copy of the firmware SDK, tomorrow).

## Good to know
- Test containers and --privileged for debugging FUSE.
- runner-01 and runner-02 use /tmp/ci-artifacts on NFS; JOB_SLOT exists.
- Node 22.11 and the fast-crc addon.
- Re-runs: ci-canary and prod-release queues.
- Tried --no-cache on the nightly build.

## Other notes
- Tried max-parallel: 1 for checksum errors.
MD
