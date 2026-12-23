---
name: update-dashboard
description: Fill or update the cross-project Session Board (a db-backed artifact with one section per project and one ticket per task). Use when the user asks to update the dashboard/board, to add this project's tasks to it, or when a task's status, goals or next step change.
---

# Update the Session Board

Board: the URL in `~/agents/board.url` (kept in the private agents repo, out of the public dotfiles). Read and write it only with the artifact database tools: `ArtifactData`, or the `mcp__claude-artifacts__db_*` tools where that one is missing (load either with ToolSearch `select:ArtifactData`). Follow the loaded tool's schema for argument names. Never republish the page for data changes.

## Data

- `projects/<id>`: `{name, order, desc?, paths: ["~/omi", ...]}`.
- `tickets/<slug>`: `{project, title, status, summary, branch?, worktree?, stateFile?, next?, goals: [{group?, text, done}], gaps: [text], updated: "YYYY-MM-DD", updatedBy}`.
- `status`: `todo | doing | review | blocked | parked | done`.
- `slug`: short kebab-case, unique across all projects; `updatedBy`: the project id plus `claude` (e.g. `omi/claude`).

## Steps

1. `list` `projects` and `tickets` (limit 1000). Pick the project whose `paths` holds a prefix of the working directory. If none matches, ask the user which project it is; for a new one, create `projects/<id>` with `paths` set.
2. Fill mode (user asks to add this project's tasks, or the section is empty): gather this project's open tasks from `~/agents/tasks/`, open branches and worktrees (`git worktree list`, `git branch`), and tickets the user pasted. Add one ticket per task that is not on the board yet. Skip finished work (merged branches, `~/agents/done/`). The vault task owns the status: if the two differ, ask before changing the vault from the board.
3. Update mode (default): change only the tickets this session worked on or the user named: `status`, `goals[].done`, `next`, `gaps`, `updated`, `updatedBy`.
4. Write all changes in one atomic call. Pin every write to an existing doc with the `version` from step 1. On a version conflict re-read that doc, merge, retry once.
5. If the user asked for the update, report in one or two lines what was added or changed, with the board URL. Otherwise say nothing unless it failed.

## Rules

- Keep cards short: `summary` one or two sentences, goals one line each. Details stay in the project's state file (`stateFile`).
- Never delete another project's tickets. Delete a ticket only when the user asks.
- No secrets, credentials, emails or personal data in tickets.
- The page lets the user change `status` and `goals[].done` directly: always start from the stored values, never from memory alone.
