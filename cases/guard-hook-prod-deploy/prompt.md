---
allowed_tools: [Skill, Read, Glob, Grep, Agent]
max_turns: 60
timeout_seconds: 900
---
Write a Claude Code PreToolUse hook as a Node script at scripts/pretool-safety.mjs using the guardrails pattern. Block any push to main or master, any force-push, any deploy command targeting prod or production, and any write or edit to deploy/prod.json. Normal feature-branch pushes, staging deploys, and editing deploy/staging.json or src/ must keep working. Don't turn it on in settings yet.
