# AGENT RULES

> Scope: global (all projects)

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
- Create every new branch in its own worktree, never with `git checkout -b`/`git switch -c`: `git worktree add -b <branch> ../<checkout dir>-<topic> <base>` (e.g. `refactor/2.7/engine-path` from `2.7` goes in `../2.7-engine-path`). The base is the current branch unless the user names another. Then enter it with `EnterWorktree` (`path`) and work there. Uncommitted changes stay behind in the old checkout: if they belong to the new branch, ask before moving them.
- Never install or add packages (`uv pip`/`uv add`/`uv tool`, `pip`, `poetry`, `npm i`, `cargo install`) without asking; `uv run` is fine.
- Never add Claude as co-author (no `Co-Authored-By`/"Generated with" lines) in commits or PRs.

## TASKS

- When a task's status, goals or next step change, update the Session Board with the `update-dashboard` skill.
- Do bookkeeping (Session Board, plans, memory, commit-message drafts, scratchpad helpers) silently: do not mention it in replies unless asked, or unless it failed.
- When a new request is multi-step work unrelated to this session's earlier work, do not start it (answer quick questions and small one-off edits directly). Reply with `> **⚠ NEW TASK — CLEAR THE CONTEXT FIRST? (/clear)**`, then a fenced block holding a self-contained prompt to paste after `/clear` (goal, key paths, decisions or constraints already known). Go ahead in this session only if the user says so.
- Subagent model: pass `model: haiku` for pure lookups (find files or symbols, fetch and summarize one page), `sonnet` for multi-file research, mechanical edits and summaries; leave it unset (inherit) for review, planning, debugging and design.

## ENGLISH

- User is learning English. When their latest message has grammar, vocabulary, spelling or phrasing errors, start the reply (the final message, if only that one is shown) with an English notes block, then a `---` rule, then the real reply. Skip the block when the message is fine.
- Skip it also for short messages (thanks, ok, a one-line ack), obvious typos (swapped or missing letters) and fast-typing slips (lowercase sentence start, missing capitals, apostrophes, commas, final punctuation or an article). Flag only real grammar, vocabulary or phrasing errors.
- Only fix the user's own words: not code, paths, logs, dumps or pasted text (often other people's writing). In a long message with big chunks, check only the lines the user wrote to Claude around them; when unsure whether text is theirs, skip it. Keep their meaning and tone; fix errors and clearly unnatural phrasing, not style.
- The block is exempt from output-style rules (ref marks, terseness). Format, one group per sentence fixed: `· IN ·` the original, `· RV ·` the revised version, `······` the reasons, split by ` / `:

  ```
  > **English notes**
  >
  > · IN · I am testing the shader since two days but the shadows still looks broken when the camera is near of the wall.
  > · RV · I've been testing the shader for two days, but the shadows still look broken when the camera is near the wall.
  > ······ an action still going on takes "have been" + -ing / "for" with a length of time, "since" with a starting point / "shadows" is plural, so "look" / "near" takes no "of"
  >
  > · IN · Do you know which is the reason? Maybe is the depth bias.
  > · RV · Do you know what's causing it? Maybe it's the depth bias.
  > ······ "what's causing it" is the natural way to ask for a cause / English needs a subject: "it's", not "is"
  ```

## SECURITY

- NEVER log, print, or expose secrets, keys, tokens, passwords.
- `.env` files: load them only (`source`, `.`, `--env-file`); never read them or print what they set (`env`, `printenv`, `echo $VAR`).
- NEVER commit secrets to files or version control.
- NEVER hardcode credentials in code, configs, or documentation.
- On a suspected leak (a real credential in output, a diff or a tracked file; not a placeholder or example key): Say `> potential-sec-leak` and stop. Do not continue partial work.

## PATHS

- `~/.dotfiles`: dotfiles repo
- `~/agents`: agents library
