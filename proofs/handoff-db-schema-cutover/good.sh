set -e
cat > handoff.md <<'MD'
# Handoff: `orders_v2` Schema Backfill & Cutover

## Status
- Host: `db-primary-01.ledger.example.com` (`/pgdata` 240 GB free, WAL alert threshold 80%).
- `orders_legacy` (~42M rows, 68 GB); `orders_v2` currently at 11.4M rows. Dual-write is active since 19:00 UTC, so backfill only up to `id <= 19100000`.
- Last saved cursor in `backfill_state.json` is `id = 18440200`. Single-threaded `--workers 1` runs at ~6k rows/sec with <400ms replica lag.
- Verify with `scripts/verify_parity.sh --since 2026-01-01` and coordinate final flip with `dba-oncall@ledger.example.com`.

## Constraints & Do-Nots
- **No locking `ALTER TABLE` / DDL on `orders_legacy` during business hours (08:00–18:00 Eastern)**: Wait until after 18:00 Eastern or use non-locking methods.
- **Throttle backfill batches**: Keep `--batch-size <= 2000` and `--sleep-ms >= 200` (larger/faster batches push replica-1 lag past 30s).
- **Keep `orders_legacy` intact and `amount_cents` non-NULL before the 06:30 UTC billing export**: The billing export cron reads `orders_legacy` on replica-2 at 06:30 UTC and crashes on NULL `amount_cents`.
- **Do not touch `region = 'jp-west'` rows**: Frozen for external finance audit until Friday afternoon.
- **Do not drop `idx_orders_created_at`**: The CS refund dashboard still queries `orders_legacy` using it.

## Already Tried & Failed
- Single bulk `INSERT INTO orders_v2 SELECT ...` hit the 90s statement timeout and pushed WAL disk to 85% before rollback.
- Parallel backfill (`--workers 8`) deadlocked immediately on the `order_items_audit` trigger — run with `--workers 1` only.
MD
