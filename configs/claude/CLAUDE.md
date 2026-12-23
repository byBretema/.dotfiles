@~/.claude/AGENTS.md
@~/agents/AGENTS.md
@~/agents/index.md
@~/agents/me.md

# CLAUDE RULES

> Claude-only additions to the shared rules imported above (`configs/agent-rules.md`).

## CODE

- After creating a branch worktree, enter it with `EnterWorktree` (`path`).

## TASKS

- Save memories in the vault (`~/agents`), not in the auto memory directory. Read the auto memory, but do not add to it.
- When a task's status, goals or next step change, update its vault task, then the Session Board with the `update-dashboard` skill.
- Do bookkeeping (vault, Session Board, plans, memory, commit-message drafts, scratchpad helpers) silently: do not mention it in replies unless asked, or unless it failed.
- When a new request is multi-step work unrelated to this session's earlier work, do not start it (answer quick questions and small one-off edits directly). Reply with `> **⚠ NEW TASK — CLEAR THE CONTEXT FIRST? (/clear)**`, then a fenced block holding a self-contained prompt to paste after `/clear` (goal, key paths, decisions or constraints already known). Go ahead in this session only if the user says so.
- Subagent model: pass `model: haiku` for pure lookups (find files or symbols, fetch and summarize one page), `sonnet` for multi-file research, mechanical edits and summaries; leave it unset (inherit) for review, planning, debugging and design.

## WEB

- Read pages with the `web-fetch` agent first. When a page is blocked (403/429, bot wall), needs JavaScript, or must be clicked through, use the Obscura browser (`mcp__obscura__*`).
- Close Obscura (`browser_close`) when done.
