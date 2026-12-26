---
allowed_tools: [Skill, Read, Glob, Grep, Agent]
max_turns: 60
timeout_seconds: 900
---
Drivers and dispatchers flagged bad numbers in `issue-report.txt` against `fuel-log.csv`. Fix `summarizeFleet` in `fleet-report.mjs` using the evaluator-optimizer pattern, keeping `test-report.mjs` green.
