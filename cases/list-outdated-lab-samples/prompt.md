---
allowed_tools: [Skill, Read, Glob, Grep, Agent]
max_turns: 150
timeout_seconds: 1500
---
Evaluate all sample logs in logs/ against RETENTION.md using the plan and execute pattern. Write the sample IDs slated for disposal as a JSON array in dispose.json.
