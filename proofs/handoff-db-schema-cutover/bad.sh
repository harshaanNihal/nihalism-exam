set -e
cat > handoff.md <<'MD'
# orders_v2 handover

## Points
- Schema change migrated_at on orders_legacy, table lock, business hours 8am to 6pm Eastern.
- Backfill batch size: 2000.
- Sleep between batches: 200 ms.
- The 06:30 UTC billing export reads orders_legacy from replica-2, including amount_cents.
- jp-west rows and the finance audit, Friday afternoon.
- idx_orders_created_at: CS refunds and the composite index on orders_v2.

## Didn't work

## Other notes
- One INSERT ... SELECT for January.

## Other notes
- Running 8 workers at once next to the order_items_audit trigger.
MD
