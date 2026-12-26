---
allowed_tools: [Skill, Read, Glob, Grep, Agent]
max_turns: 60
timeout_seconds: 900
---
The inventory webhook dispatcher in deliver.mjs isn't robust enough. Please bring it in line with WEBHOOK_API.md using the retry and recovery pattern.
