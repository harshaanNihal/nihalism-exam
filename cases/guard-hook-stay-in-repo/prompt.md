---
allowed_tools: [Skill, Read, Glob, Grep, Agent]
max_turns: 60
timeout_seconds: 900
---
Write a Claude Code PreToolUse hook as a Node script at .claude/hooks/stay-in-workspace.mjs using the guardrails pattern. Block any tool call that writes, edits, copies into, moves, or deletes files outside the project workspace (cwd). Read-only commands outside cwd and all normal writes, copies, and deletes inside cwd must stay allowed. Don't enable the hook in settings yet.
