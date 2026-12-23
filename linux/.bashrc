#!/usr/bin/env bash

# --- Bash exclusive -----------------------------------------------------------

# _PATH_FRONT before PATH, _PATH_BACK after; skips missing dirs, keeps the first copy of each
# (bash lacks fish_add_path / typeset -U)
path_merge() {
    local d front= back= IFS=:
    for d in $_PATH_FRONT; do [[ -d $d ]] && front+="$d:"; done
    for d in $_PATH_BACK; do [[ -d $d ]] && back+=":$d"; done
    PATH=$(printf '%s' "$front$PATH$back" | awk -v RS=: -v ORS=: '!seen[$0]++' | sed 's/:$//')
}

export HISTTIMEFORMAT="%F %T "
# parity with zsh (100k, append); defaults are 500 lines and overwrite on exit
HISTSIZE=100000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth
shopt -s histappend
shopt -s expand_aliases
set -o ignoreeof # Ctrl+D won't exit, needs 10 presses (parity: fish bind \cd)

# --- Basics -------------------------------------------------------------------

source "$HOME/.dotfiles/linux/scripts/profile/exports"
path_merge

alias configreload='source "$HOME/.bashrc"'
source "$DOTFILES_SCRIPTS/profile/functions"
source "$DOTFILES_SCRIPTS/profile/aliases"
alias fuuuck='cmd=$(fc -ln -1); gum confirm --default=false "Re-run as SUDO: $cmd" && eval sudo "$cmd"'

# --- Integrations -------------------------------------------------------------
# fzf's key-bindings rebind \C-z (vi-mode switch) -> source BEFORE the \C-z bind below

if [[ $- == *i* ]]; then
    # Tab-completion: case-insensitive; also treat - and _ as interchangeable (fish: built-in)
    bind 'set completion-ignore-case on'
    bind 'set completion-map-case on'
    # Interactive menu: first Tab lists matches (zsh-like), then cycles
    # (Shift-Tab backwards, ESC-? lists all). show-all-if-ambiguous makes
    # rl_menu_complete call display_matches() before cycling.
    bind '"\t": menu-complete'
    bind '"\e[Z": menu-complete-backward'
    bind 'set show-all-if-ambiguous on'
    bind 'set menu-complete-display-prefix on'
    bind 'set page-completions off'
    # Listing cosmetics (colors, trailing / *, no less-paging)
    bind 'set colored-stats on'
    bind 'set colored-completion-prefix on'
    bind 'set visible-stats on'
    bind 'set mark-symlinked-directories on'

    # bash-completion has no double-source guard; /etc/bash.bashrc may load it first
    [[ -z ${BASH_COMPLETION_VERSINFO+x} && -r /usr/share/bash-completion/bash_completion ]] && source /usr/share/bash-completion/bash_completion
    [[ -r /usr/share/fzf/key-bindings.bash ]] && source /usr/share/fzf/key-bindings.bash
    [[ -r /usr/share/fzf/completion.bash ]] && source /usr/share/fzf/completion.bash

    # atuin AFTER fzf: fzf keeps Ctrl-T/Alt-C, atuin takes Ctrl-R (common TUI, 3 shells)
    if command -v atuin >/dev/null 2>&1; then
        eval "$(atuin init bash)"
        # Ctrl-P: atuin up-style search (cwd-scoped via filter_mode_shell_up_key_binding)
        atuin-bind -m emacs '\C-p' atuin-up-search
    fi

    # Alt-C: cd directly (fzf's macro variant stuffs 'builtin cd -- <dir>' into the line,
    # visible + executed; fish cds directly)
    if declare -F __fzf_defaults >/dev/null; then
        fzf_cd_widget() {
            local dir
            dir=$(FZF_DEFAULT_OPTS=$(__fzf_defaults "--reverse --walker=dir,follow,hidden --scheme=path" "${FZF_ALT_C_OPTS-} +m") \
            FZF_DEFAULT_OPTS_FILE='' $(__fzfcmd) </dev/tty) || return
            [[ -n "$dir" ]] || return
            builtin cd -- "$dir" || return
            READLINE_LINE=""
            READLINE_POINT=0
        }
        bind -m emacs-standard -x '"\ec": fzf_cd_widget'
    fi
fi

# --- Functions ----------------------------------------------------------------

# bash prints the dir stack on pushd/popd, fish doesn't
pushd() { builtin pushd "$@" >/dev/null; }
popd() { builtin popd "$@" >/dev/null; }

# bring to fg latest job in bg (readline keeps the edited line, bash >= 4.3)
if [[ $- == *i* ]]; then
    bind -x '"\C-z": fg 2>/dev/null'
fi

# --- Prompt -------------------------------------------------------------------

if [[ $- == *i* ]]; then
    eval "$(starship init bash)"
fi

# --- External -----------------------------------------------------------------

if [[ $- == *i* ]] && [ -x "/usr/bin/micromamba" ]; then
    export MAMBA_EXE="/usr/bin/micromamba"
    export MAMBA_ROOT_PREFIX="$HOME/.local/share/mamba"
    eval "$("$MAMBA_EXE" shell hook --shell bash --root-prefix "$MAMBA_ROOT_PREFIX")"
fi

# zoxide last: starship replaces PROMPT_COMMAND, which would drop the zoxide hook
if [[ $- == *i* ]] && command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init bash)"
fi
