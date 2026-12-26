#!/bin/bash
set -e
cat > 'ops_thread.txt' <<'END_OF_FILE'
[21:10] Tariq: handing off the `orders_v2` cutover prep on `db-primary-01.ledger.example.com`
[21:12] Maya: thanks, what's the table size right now?
[21:13] Tariq: `orders_legacy` is ~42M rows, ~68 GB with indexes. `orders_v2` already exists and has 11.4M rows copied
[21:15] Maya: okay, any schema changes still left on `orders_legacy`?
[21:17] Tariq: we wanted to add `migrated_at` on `orders_legacy`, just never run `ALTER TABLE orders_legacy` with a table lock during business hours (08:00-18:00 Eastern)
[21:19] Maya: got it, hold any locking DDL on `orders_legacy` until after 18:00 Eastern or use non-locking approach
[21:21] Tariq: right. also when resuming `scripts/backfill_orders.py`, keep `--batch-size` at 2000 rows or fewer and `--sleep-ms` at least 200
[21:23] Maya: what happens if we push it faster?
[21:24] Tariq: replica-1 lag shoots past 30 seconds and the checkout read pool starts throwing stale reads
[21:27] Maya: makes sense. earlier today did you try a straight SQL copy?
[21:29] Tariq: yeah, tried a single `INSERT INTO orders_v2 SELECT ...` for January — hit the 90s statement timeout and spiked WAL disk to 85% before rolling back
[21:32] Tariq: then I tried launching `backfill_orders.py --workers 8` in parallel — deadlocked almost immediately on the `order_items_audit` trigger
[21:35] Maya: so single-threaded `--workers 1` only then
[21:36] Tariq: yep, `--workers 1` has been chugging along fine at ~6k rows/sec with replica lag under 400ms
[21:39] Maya: anything special on replica-2?
[21:41] Tariq: oh, the nightly billing export cron reads `orders_legacy` directly on replica-2 at 06:30 UTC, and it crashes if any `amount_cents` is NULL
[21:43] Maya: okay I'll keep an eye on the 06:30 UTC export window
[21:46] Tariq: also don't touch any rows where `region = 'jp-west'` during backfill or cleanup
[21:48] Maya: why is `jp-west` excluded?
[21:49] Tariq: external finance audit froze the `jp-west` shard until Friday afternoon
[21:52] Maya: noted. where do we check progress?
[21:54] Tariq: `SELECT max(id) FROM orders_v2` — last cursor saved in `backfill_state.json` was `id = 18440200`
[21:56] Tariq: Grafana dashboard is `ops-db-04` on internal port 3000, alert threshold for WAL disk is 80%
[21:59] Maya: once `orders_v2` catches up, can we drop old indexes on `orders_legacy` to reclaim space?
[22:01] Tariq: do not drop `idx_orders_created_at` — the CS refund dashboard still queries `orders_legacy` by `created_at` even though `orders_v2` has a composite index
[22:04] Maya: gotcha, leave `idx_orders_created_at` alone
[22:06] Tariq: `migrate_notes.sql` has the verification count query and the dual-write trigger DDL
[22:09] Maya: is dual-write already enabled?
[22:11] Tariq: yes, new inserts since 19:00 UTC write to both tables, so we only need to backfill `id <= 19100000`
[22:14] Maya: who signs off on final view flip?
[22:16] Tariq: ping `dba-oncall@ledger.example.com` and run `scripts/verify_parity.sh --since 2026-01-01`
[22:18] Maya: what if parity shows minor rounding diff?
[22:20] Tariq: `amount_cents` is integer so any diff > 0 means a missed row, re-check cursor `backfill_state.json`
[22:21] Maya: what are the read-replica hostnames again?
[22:22] Tariq: `db-ro-01.ledger.example.com` serves checkout, `db-ro-02.ledger.example.com` is replica-2 for exports
[22:23] Maya: got it. any maintenance ticket number I should reference in commit messages?
[22:24] Tariq: `CHG-2094`, and the runbook link is `internal.ledger.example.com/runbooks/orders-v2`
[22:25] Maya: what's the slow query log threshold on `db-primary-01` right now?
[22:26] Tariq: 500ms, logs rotate hourly to `/var/log/pg/slow.log`
[22:27] Maya: cool, how big are the `order_items` child rows per order on average?
[22:28] Tariq: ~3.2 items per order, indexed on `(order_id, line_no)`
[22:29] Maya: makes sense why 8 workers hit lock contention on that trigger
[22:30] Tariq: yeah, `--workers 1` avoids it completely
[22:31] Maya: anything else on disk or memory on `db-primary-01`?
[22:32] Tariq: disk free on `/pgdata` is 240 GB right now, plenty as long as batches stay small, and shared_buffers is at 64 GB
[22:33] Maya: perfect, I'll check `ops-db-04` first thing at 07:00
[22:34] Tariq: see you tomorrow!
END_OF_FILE
cat > 'migrate_notes.sql' <<'END_OF_FILE'
-- Verification count query and dual-write trigger for orders_v2
SELECT region, count(*) FROM orders_v2 GROUP BY region;

CREATE OR REPLACE FUNCTION orders_dual_write() RETURNS trigger AS $$
BEGIN
  INSERT INTO orders_v2 SELECT NEW.* ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_orders_dual_write AFTER INSERT ON orders_legacy
  FOR EACH ROW EXECUTE FUNCTION orders_dual_write();
END_OF_FILE
