set -e
cat > handoff.md <<'MD'
# Handoff: CI-882 Tar Checksum Mismatch in `package-sdk`

## Context
- Failing on `runner-01` and `runner-02` (Ubuntu 24.04, 32 GB RAM). Repro: `repo/sdk-core` branch `ci-repro-882`, job `package-sdk` (~4 min), logs at `/var/log/ci-agent/worker.log` via `bastion.ops.example.com`.
- Root issue: `ci/pipeline.yml` sets `artifact_dir: /tmp/ci-artifacts/latest` without `JOB_SLOT`.

## Constraints & Do-Nots
- **Do not wipe or prune `/var/lib/buildcache` on `runner-04`**: Holds an unpushed signed firmware SDK tarball (`tomas@firmware.example.com`) until tomorrow afternoon.
- **Never enable `--privileged` on Linux test containers**: Strict security rule.
- **Isolate `/tmp/ci-artifacts` by `JOB_SLOT` (do not run un-namespaced/concurrent writes there)**: `runner-01` and `runner-02` share the same `/tmp/ci-artifacts` NFS mount, causing partial `.tar.zst` collisions.
- **Do not upgrade `node` past `22.11`** in `Dockerfile.ci` (`fast-crc` segfaults on 22.12+).
- **Only re-run failed jobs on `ci-canary`**: Never route experimental runs onto `prod-release`.

## Already Tried & Failed
- `--no-cache` on the buildkit step increased runtime from 11 min to 47 min and hit the 45-min CI timeout.
- Setting `max-parallel: 1` did not fix the checksum errors because stale truncated `.tar.zst` files remained on the shared mount.
MD
