---
allowed_tools: [Skill, Read, Glob, Grep, Agent]
max_turns: 150
timeout_seconds: 1500
---
Inspect every thread in threads/ using BOOKING_RULES.md and the plan and execute pattern. Save a JSON array of unresolved conflict thread IDs to conflicts.json.
