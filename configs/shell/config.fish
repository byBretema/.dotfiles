#!/usr/bin/env fish

# --- Basics -------------------------------------------------------------------

source "$HOME/.dotfiles/configs/shell/exports"

# -P: session-only; without it fish_add_path persists into the universal fish_user_paths,
# which drifted between sessions (/usr/bin ended up ahead of ~/.local/bin).
# -m: move entries inherited from a parent shell (front, or back with -a) instead of skipping them.
# Missing dirs are skipped by fish_add_path itself.
set -qU fish_user_paths; and set -Ue fish_user_paths

fish_add_path -Pm (string split : -- $_PATH_FRONT)
fish_add_path -Pma (string split : -- $_PATH_BACK)

# Scripts and `fish -c` only need the environment. return, not exit: exit would end the shell.
status is-interactive; or return

alias configreload='source $HOME/.config/fish/config.fish'
source "$DOTFILES/configs/shell/aliases"
alias fuuuck='set cmd (history search --max 1); and gum confirm --default=false "Re-run as SUDO: $cmd"; and eval sudo $cmd'

# --- Functions ----------------------------------------------------------------

# cd into the dir a helper script left in a target file (scripts can't cd the parent shell)
# (per-user runtime dir: a fixed /tmp file could be planted by another user)
function _cd_from_file -a name
    set -q XDG_RUNTIME_DIR; or return
    set -l target (cat $XDG_RUNTIME_DIR/$name 2>/dev/null)
    if test -n "$target"; and test -d "$target"
        cd "$target"
    end
end

# git worktree add/switch + cd
function gwa
    git_worktree_add $argv
    _cd_from_file git_worktree_add_target
end
function gws
    git_worktree_switch $argv
    _cd_from_file git_worktree_switch_target
end

# greeting
function fish_greeting
end

# mkdir + cd
function mkcd -a dir
    mkdir -p "$dir" && pushd "$dir"
end

# yazi
function y
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    command yazi $argv --cwd-file="$tmp"
    if read -z cwd <"$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end

# bring to fg latest job in bg
bind \cz 'fg 2>/dev/null; commandline -f repaint'

# Ctrl+D never exits (default is delete-or-exit)
bind \cd delete-char

# --- Prompt -------------------------------------------------------------------

starship init fish | source

# --- External -----------------------------------------------------------------

type -q zoxide; and zoxide init fish | source
type -q fzf_key_bindings; and fzf_key_bindings

# atuin AFTER fzf: fzf keeps Ctrl-T/Alt-C, atuin takes Ctrl-R
if type -q atuin
    atuin init fish | source
    # Ctrl-P: same as atuin's up-arrow search (cwd-scoped)
    bind \cp _atuin_bind_up
end
