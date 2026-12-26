#!/bin/bash
set -e
cat > 'search_chat.txt' <<'END_OF_FILE'
[23:05] Owen: passing over SRCH-304, rebuilding hardware catalog index into `catalog_v9` for nutbolt.example.com
[23:07] Tessa: thanks! is `catalog_v9` created yet?
[23:08] Owen: schema is applied on `search-01.nutbolt.example.com:9200`, 0 docs indexed so far
[23:10] Tessa: okay, once docs are loaded, can I flip the `catalog_live` alias right away?
[23:12] Owen: hold on — do not swap `catalog_live` until `eval_queries.py` shows the zero-result query rate on `catalog_v9` is under 2%
[23:14] Tessa: got it, run `eval_queries.py` first and require < 2% zero-results
[23:16] Owen: also never kick off the full reindex while `bulk_price_import` is running between 02:00 and 03:30 UTC
[23:18] Tessa: why not during `bulk_price_import`?
[23:19] Owen: the importer locks SKU rows in the catalog DB and our indexer ends up caching stale pre-import prices
[23:22] Tessa: ok, avoid 02:00-03:30 UTC. anything else in the config repo?
[23:24] Owen: yeah, about `synonyms_en.txt`, that same file is consumed by the B2B quote autocomplete service, which crashes if any line has more than 4 comma-separated terms
[23:26] Tessa: okay I'll make sure we don't add 5+ term lines to `synonyms_en.txt`
[23:29] Owen: earlier I tried increasing shard count from 3 to 12 to speed up indexing
[23:31] Owen: didn't help — p99 search latency jumped from 45ms to 190ms due to scatter-gather overhead, so stick to 3 shards
[23:34] Tessa: 3 shards it is. did you also tweak the analyzer?
[23:36] Owen: tried putting custom stemmer override rules inline inside `index_settings.json`
[23:38] Owen: failed index creation immediately with `illegal_argument_exception` because of filter ordering; use external file `stemmer_overrides.txt` instead
[23:41] Tessa: noted, no inline stemmer overrides. what about the `min_gram` setting on `part_number`?
[23:43] Owen: keep `min_gram: 3` on `part_number` fields — dropping it to 2 blows heap memory past 16 GB
[23:45] Tessa: gotcha, leave `min_gram: 3`. after swapping `catalog_live` to `catalog_v9`, can we delete `catalog_v8`?
[23:47] Owen: do not delete `catalog_v8` for at least 48 hours after the swap in case we have to roll back
[23:49] Tessa: okay keep `catalog_v8` for >= 48h. how many total SKUs are we indexing?
[23:51] Owen: 1.42 million active SKUs, takes ~38 minutes with `--batch 500`
[23:53] Tessa: command to run the reindex?
[23:54] Owen: `python3 scripts/reindex_catalog.py --target catalog_v9 --shards 3 --batch 500`
[23:56] Tessa: and `eval_queries.py` command?
[23:57] Owen: `python3 scripts/eval_queries.py --index catalog_v9 --baseline eval/top_5000.txt`
[23:59] Tessa: what's the current zero-result rate on `catalog_v8` for comparison?
[00:01] Owen: 1.4% on `top_5000.txt`, p99 latency 44ms
[00:03] Tessa: where are the cluster health metrics?
[00:04] Owen: `GET http://search-01.nutbolt.example.com:9200/_cluster/health` — heap should stay under 70%
[00:06] Tessa: any special synonyms waiting to be added for metric bolts?
[00:07] Owen: `hex bolt, hex cap screw, machine bolt, cap screw` — 4 terms, fits cleanly
[00:09] Tessa: any special auth on the search node?
[00:10] Owen: read from `~/.netrc` (`search-ops`), don't commit `.netrc`
[00:12] Tessa: who gets paged if search latency spikes?
[00:13] Owen: `search-oncall@nutbolt.example.com`
[00:15] Tessa: any other index aliases besides `catalog_live`?
[00:16] Owen: `catalog_preview` points to `catalog_v9` already for QA spot checks
[00:17] Tessa: how many replicas does `catalog_v9` use?
[00:18] Owen: 1 replica per shard (`3` primaries + `3` replicas across 3 data nodes)
[00:19] Tessa: what's the refresh interval during the bulk load?
[00:20] Owen: `reindex_catalog.py` temporarily sets `refresh_interval: 30s` and flips back to `1s` at the end
[00:21] Tessa: nice, any special query filters in `eval_queries.py`?
[00:22] Owen: tests exact SKU lookups, fractional inch measurements (`3/8-16`), and brand synonyms
[00:23] Tessa: cool, thanks Owen, get some sleep!
[00:24] Owen: thanks, night!
END_OF_FILE
