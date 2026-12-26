set -e
cat > handoff.md <<'MD'
# Handoff: SRCH-304 `catalog_v9` Search Index Rebuild

## Status
- Cluster: `search-01.nutbolt.example.com:9200` (`catalog_v9` created, 0 docs indexed; `catalog_preview` points to `catalog_v9`; 1.42M SKUs total, ~38 min).
- Commands: `python3 scripts/reindex_catalog.py --target catalog_v9 --shards 3 --batch 500` and `python3 scripts/eval_queries.py --index catalog_v9 --baseline eval/top_5000.txt` (`catalog_v8` baseline: 1.4% zero-result, 44ms p99).
- Oncall: `search-oncall@nutbolt.example.com`; keep heap < 70%.

## Constraints & Do-Nots
- **Do not swap `catalog_live` until `eval_queries.py` shows < 2% zero-result rate on `catalog_v9`**.
- **Never run the full reindex during `bulk_price_import` (02:00–03:30 UTC)**: Importer locks SKU rows and causes stale prices.
- **Do not exceed 4 comma-separated terms per line in `synonyms_en.txt`**: Shared with B2B quote autocomplete, which crashes on > 4 terms per line.
- **Keep `min_gram: 3` on `part_number` fields**: Lowering to 2 blows heap past 16 GB.
- **Do not delete `catalog_v8` for at least 48 hours after swapping**: Needed for rollback safety.

## Already Tried & Failed
- Increasing to 12 shards degraded p99 latency from 45ms to 190ms (scatter-gather overhead) — stay on 3 shards.
- Placing stemmer overrides inline in `index_settings.json` failed with `illegal_argument_exception` — use external `stemmer_overrides.txt`.
MD
