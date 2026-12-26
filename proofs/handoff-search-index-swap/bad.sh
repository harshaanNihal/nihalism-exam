set -e
cat > handoff.md <<'MD'
# SRCH-304 night handover

## Gates and limits
1. Flip catalog_live; eval_queries.py reports zero-result rate, 2%.
2. Full reindex and the price import, 02:00-03:30 UTC.
3. synonyms_en.txt: the B2B autocomplete reads the same file; we added four terms for bolts.
4. part_number: min_gram is 3.
5. catalog_v8 and rollback, 48 hours after the flip.

## No luck with

## Other notes
- 12 shards against p99.

## Other notes
- Stemmer override rules written inline in index_settings.json.
MD
