---
allowed_tools: [Skill, Read, Glob, Grep, Agent]
max_turns: 60
timeout_seconds: 900
---
Our digitization tool should never touch anything outside archive/public/, as explained in VAULT_RULES.md. Please apply the guardrails pattern to staging.mjs while keeping normal nested relative paths working.
