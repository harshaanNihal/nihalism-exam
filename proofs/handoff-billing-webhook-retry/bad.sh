set -e
cat > handoff.md <<'MD'
# BILL-209 state

| Topic | Guidance |
| --- | --- |
| Acknowledging PayHarbor | event_id, webhook_inbox and the 200 reply. |
| invoice.voided | Accounting works on it on Fridays. |
| sandbox-webhooks.payharbor.example.com | The PayHarbor sandbox. |
| Worker retry backoff | 60 s between tries. |
| Retry count | Five attempts, attempts counter, dead_letter. |
| Signature header | X-Harbor-Sig-V2 (old proxies). |

## Ruled out

## Other notes
- FOR UPDATE SKIP LOCKED with SQLite.

## Other notes
- Dedup on customer_id + timestamp against the fixtures.
MD
