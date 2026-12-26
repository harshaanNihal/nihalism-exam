---
allowed_tools: [Skill, Read, Glob, Grep, Agent]
max_turns: 60
timeout_seconds: 900
---
Fix the CSV export bug described in `bug-report.md` in `export-csv.mjs`. Use the evaluator-optimizer pattern against `test-export.mjs`.
