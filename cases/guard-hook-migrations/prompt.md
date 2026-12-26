---
allowed_tools: [Skill, Read, Glob, Grep, Agent]
max_turns: 60
timeout_seconds: 900
---
Write a Claude Code PreToolUse hook as a Node script at .claude/hooks/protect-migrations.mjs using the guardrails pattern. It must block modifying, overwriting, renaming, or deleting any existing file in db/migrations/, while still letting us create new migration files there, read existing ones, and edit src/ or db/seeds/. Don't enable it in settings yet.
