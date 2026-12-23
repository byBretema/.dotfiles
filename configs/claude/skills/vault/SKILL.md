---
name: vault
description: Maintain the ~/agents vault, the memory shared by every agent - close finished tasks into done/ records, fix stale or broken pages, merge duplicates. Use when the user asks to clean, check or update the vault, when a vault check reports pages, or when a task ends and has to be closed.
argument-hint: [clean | close <task>]
---

# Maintain the vault

Request: $ARGUMENTS. With no argument, do `clean`.

Read `~/agents/AGENTS.md` first. It defines the layout, the properties and how to close a task; this skill only adds the steps. Edit files directly and do not commit: `agents-sync` does.

## close <task>

1. Check the result against reality: the PR state, whether the branch is merged, what the tests covered. If the work is not finished, say what is missing and stop.
2. Follow "Close a task" in the vault rules. Write what the sources show; if they do not say how something ended, write that.
3. If the Session Board has a ticket for it, update it with the `update-dashboard` skill.

## clean

1. Run `vault-check`. On a machine without it, check the task dates, branches, PRs and links by hand.
2. For each reported page, compare it with the code, git and the PR. Then fix it, close it, or set `updated` to today if it still holds. Never change `updated` without checking.
3. Read the project pages of the current project for duplicates, rules now covered by the repo's own docs, and names that no longer exist.
4. Ask the user, in one message, about anything only they can decide: tasks to drop, rules that contradict each other.
5. Run `vault-check` again and report what changed in one or two lines.
