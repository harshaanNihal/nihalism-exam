---
allowed_tools: [Skill, Read, Glob, Grep, Agent]
max_turns: 60
timeout_seconds: 900
---
Fix the reorder bugs described in `manager-note.txt` against `stock.json`. Use the evaluator-optimizer pattern and verify `test-reorder.mjs` stays green.
