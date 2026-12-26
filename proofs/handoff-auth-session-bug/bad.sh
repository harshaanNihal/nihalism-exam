set -e
cat > handoff.md <<'MD'
# KEST-418 pickup notes

| Area | What applies |
|---|---|
| Session cookie `sid` | SameSite=Lax today; Strict and None both came up (SSO callback). |
| prod-eu | Payroll job and 19:00 UTC; releases and bounces discussed. |
| auth-sandbox.example.com | Sandbox host; a tenants Redis cluster exists. |
| Grace window (REFRESH_WINDOW_SEC) | 300 s came up with the auditors. |
| Branches | release/v2.4 and main were both mentioned. |
| Merging the PR | Priya is on it; sign-off and merge. |

## Dead ends

## Other notes
- Session TTL 3600 -> 7200 plus clearing session_v1 keys.

## Other notes
- JS Map lock around the refresh call.
MD
