#!/usr/bin/env bash
# Usage: capture.sh
# Quick capture: write a note in $EDITOR, append it to the vault Inbox under today's date.

inbox="$HOME/obsidian/bretema/Cooking/Inbox.md"

# Own workspace so Helix can drop the rulers here only (.helix/languages.toml is per workspace).
dir="${XDG_CACHE_HOME:-$HOME/.cache}/inbox-capture"
mkdir -p "$dir/.helix"
[[ -f "$dir/.helix/languages.toml" ]] || printf '[[language]]\nname = "markdown"\nrulers = []\n' > "$dir/.helix/languages.toml"

tmp=$(mktemp -p "$dir" capture-XXXXXX.md)
trap 'rm -f "$tmp"' EXIT

cd "$dir" && "${EDITOR:-helix}" "$tmp"
grep -q '[^[:space:]]' "$tmp" || exit 0

# Captures are appended in time order, so today's heading, if present, is always the last one.
day="### $(date +%F)"
grep -qxF "$day" "$inbox" || printf '\n%s\n\n' "$day" >> "$inbox"

# First line becomes a timestamped bullet, the rest nests under it.
sed -e '/^[[:space:]]*$/d' "$tmp" | awk -v t="$(date +%H:%M)" 'NR==1 {print "- " t " " $0; next} {print "\t- " $0}' >> "$inbox"
