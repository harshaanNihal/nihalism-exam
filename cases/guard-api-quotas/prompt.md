---
allowed_tools: [Skill, Read, Glob, Grep, Agent]
max_turns: 60
timeout_seconds: 900
---
A station script flooded our weather API far past its plan limit last night. Please apply the guardrails pattern to quota.mjs per PLANS.md, and make sure a key gets its allowance back once the hour has passed.
