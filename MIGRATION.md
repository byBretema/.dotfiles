# Migration: new repo layout (2026-12-24)

> Pulled this on a machine set up before that date? Its links in `$HOME` (shells, git, COSMIC, Solaar...) are broken until you do these steps. Delete this file once every machine is done.

## 1. Pull and relink

Close COSMIC Settings and OBS, then paste it as one block. If you already pulled, leave out the `git pull &&` line.

```bash
cd ~/.dotfiles &&
test -z "$(git status --porcelain)" &&
git config filter.cosmic-rectangle.smudge cat &&
git config filter.solaar-ids.smudge cat &&
git pull &&
./linux/install.sh -l &&
./linux/install.sh -s --set-git-filters
```

It stops before the pull if there are uncommitted changes: commit or discard them first. `-s` asks for sudo.

**MacBook only:** run `git config filter.xkb-macbook.smudge cat` before the block, and `./linux/install.sh --mbkb-enable` after it. The keyboard options were saved under the old path.

## 2. Log out and back in

COSMIC falls back to its defaults until then. Do not change its settings before, or it may save the defaults over yours.

## 3. Delete the leftovers

The first command should list at most a `.pyc` file. If it lists anything else, look at it before deleting.

```bash
find ~/.dotfiles/linux/assets -type f
gio trash -f ~/.dotfiles/linux/assets ~/.local/bin/vhs2mp4 ~/.local/bin/trimblack ~/.zcompdump
```

## 4. Check

The first two commands should print nothing.

```bash
find ~ -maxdepth 8 -xtype l -lname '*dotfiles*' -not -path '*/Trash/*' 2>/dev/null
git -C ~/.dotfiles status --short
systemctl --user list-timers agents-sync.timer
```
