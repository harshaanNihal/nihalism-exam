set -e
cat > handoff.md <<'MD'
# Handoff: BILL-209 PayHarbor Webhook Idempotency

## Current State
- Branch `fix/bill-209-idempotency` (commit `a48d91c`), files: `webhook_handler.py` (`POST /webhooks/harbor`, port `8040`).
- `webhook_inbox` table exists (`id`, `event_id` UNIQUE, `event_type`, `payload_json`, `status`, `attempts`, `created_at` UTC).
- Tests: `pytest tests/test_webhooks.py -v` (5 passing, 2 failing: `test_concurrent_duplicate_event`, `test_voided_queued`). Local replay uses port 4099 + `fixtures/harbor_events.json`. Tag `sasha@payharbor-ops.example.com` for review.

## Constraints & Do-Nots
- **Never return HTTP 200 before `event_id` is durably saved in `webhook_inbox`**: Returning 200 early causes PayHarbor to drop events on crash.
- **Do not auto-process `invoice.voided` events**: Queue them as `status='manual_review'` for Friday accounting reconciliation.
- **Do not send noisy test loops or chargeback payloads to `sandbox-webhooks.payharbor.example.com`**: Sandbox posts directly to `#finance-alerts` monitored by the CFO for real chargebacks; test locally on port 4099 instead.
- **Cap worker retry backoff at <= 60 seconds and <= 5 attempts**: Higher values stall the 4-worker pool (`status='dead_letter'` + `harbor_webhook_dlq_total` after 5 attempts).
- **Do not rename or alter `X-Harbor-Sig-V2`**: Legacy merchant proxies strip any other header.

## Already Tried & Failed
- `SELECT ... FOR UPDATE SKIP LOCKED` failed in local SQLite with a syntax error (needs dialect gating or atomic `UPDATE`/status claim).
- Deduplicating by `customer_id + timestamp` failed on `fixtures/harbor_events.json`, dropping two legitimate partial refunds in the same second; must deduplicate on `event_id`.
MD
