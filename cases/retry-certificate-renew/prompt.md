---
allowed_tools: [Skill, Read, Glob, Grep, Agent]
max_turns: 60
timeout_seconds: 900
---
The IoT certificate renewal in renew.mjs needs to be made dependable against our CA (see CA_DOCS.md). Please use the retry and recovery pattern.
