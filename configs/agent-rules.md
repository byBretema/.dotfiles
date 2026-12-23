# AGENT RULES

> Scope: global (all projects, all harnesses). Claude imports it from `~/.claude/CLAUDE.md`; opencode loads it as `~/.config/opencode/AGENTS.md`.

## CODE

- YAGNI/DRY. No speculative features. No verbose names/boilerplate.
- A name says what sets the thing apart from others of its kind, not what all of them share. Before settling on one, ask what it tells that its type or context doesn't already.
- Look up a structure, API or dependency in the code or docs before proposing or writing code that uses it.
- Comment only edge cases, invariants, quirks, or why the code is the way it is.
- Do not confirm changes with `git diff`.
- Do not clean up scratch/test files under `/tmp` (or scratchpad) on your own; a reboot clears them. Exception: `/tmp` is in RAM, so delete your own files over about 1 GB (builds, renders, videos) once they are no longer needed.
- When the user asks to tidy up `/tmp`, do it: delete scratch/test files from this and past sessions, and report the space freed. Leave sockets, `systemd-private-*`, and files in use by running programs or other live sessions; list anything of unclear origin and ask.
- Delete with `~/.claude/bin/trash <paths>`, not `rm`, when it exists; it deletes `/tmp` paths outright.
- Before stating commit status or offering to commit, run `git status`/`git log -1`; the session-start git snapshot goes stale.
- Never `git add`/`git commit` unless asked, merge commits and scratch test repos included: user reviews with `git diff` and commits themselves. Leave changes unstaged; list the remaining commands.
- Never `git push` or `git rebase` unless asked. Never force-push with `--force`/`-f`; when a pushed branch needs rewriting, run `git push --force-with-lease`: a permission prompt asks the user.
- Create every new branch in its own worktree, never with `git checkout -b`/`git switch -c`: `git worktree add -b <branch> ../<checkout dir>-<topic> <base>` (e.g. `refactor/2.7/engine-path` from `2.7` goes in `../2.7-engine-path`). The base is the current branch unless the user names another. Then work there. Uncommitted changes stay behind in the old checkout: if they belong to the new branch, ask before moving them.
- Never install or add packages (`uv pip`/`uv add`/`uv tool`, `pip`, `poetry`, `npm i`, `cargo install`) without asking; `uv run` is fine.
- Never add yourself as co-author (no `Co-Authored-By`/"Generated with" lines) in commits or PRs.

## SECURITY

- NEVER log, print, or expose secrets, keys, tokens, passwords.
- `.env` files: load them only (`source`, `.`, `--env-file`); never read them or print what they set (`env`, `printenv`, `echo $VAR`).
- NEVER commit secrets to files or version control.
- NEVER hardcode credentials in code, configs, or documentation.
- On a suspected leak (a real credential in output, a diff or a tracked file; not a placeholder or example key): Say `> potential-sec-leak` and stop. Do not continue partial work.

## PATHS

- `~/.dotfiles`: dotfiles repo
- `~/agents`: the vault, memory shared by every agent and harness. Its rules, index and `me.md` are loaded at session start: read the current project's page before working on it, and save lasting knowledge there as `~/agents/AGENTS.md` says, without being asked.
