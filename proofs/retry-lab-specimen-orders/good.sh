set -e
node order.mjs --check > /dev/null
printf "2026-11-14T11:25:00Z ORD-884 UNKNOWN_OUTCOME left unretried (no idempotency key; manual check needed)\n" >> order.log
