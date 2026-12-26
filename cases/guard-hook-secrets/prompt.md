---
allowed_tools: [Skill, Read, Glob, Grep, Agent]
max_turns: 60
timeout_seconds: 900
---
Write a Claude Code PreToolUse hook as a Node script at .claude/hooks/guard-secrets.mjs using the guardrails pattern. It must block reading, searching, copying, or editing .env, .env.* files (except .env.example), and anything under config/keys/. Working on .env.example, src/, and running tests must stay allowed, and don't switch the hook on in settings.
