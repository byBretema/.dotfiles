#!/usr/bin/env zsh

# --- Basics -------------------------------------------------------------------

source "$HOME/.dotfiles/linux/scripts/profile/exports"

setopt pushd_silent # dir stack on pushd/popd stays quiet, like fish
# _PATH_FRONT before PATH, _PATH_BACK after; (N/) drops missing dirs, -U keeps the first copy
typeset -U path
path=(${^${(s.:.)_PATH_FRONT}}(N/) $path ${^${(s.:.)_PATH_BACK}}(N/))

alias configreload='source $HOME/.zshrc'
source "$DOTFILES_SCRIPTS/profile/functions"
source "$DOTFILES_SCRIPTS/profile/aliases"
alias fuuuck='cmd=$(fc -ln -1); gum confirm --default=false "Re-run as SUDO: $cmd" && eval sudo "$cmd"'

# --- Functions ----------------------------------------------------------------

# bring to fg latest job in bg
fancy-ctrl-z() {
    if [[ $#BUFFER -eq 0 ]]; then
        BUFFER="fg 2>/dev/null"
        zle accept-line
    else
        zle push-input
        zle clear-screen
    fi
}
zle -N fancy-ctrl-z
bindkey '^Z' fancy-ctrl-z

# --- Tweaks -------------------------------------------------------------------

export HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY EXTENDED_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE
setopt IGNORE_EOF # Ctrl+D won't exit, needs 10 presses (parity: fish bind \cd)

# --- Prompt -------------------------------------------------------------------

eval "$(starship init zsh)"

# --- External -----------------------------------------------------------------

if [ -x "/usr/bin/micromamba" ]; then
    export MAMBA_EXE="/usr/bin/micromamba"
    export MAMBA_ROOT_PREFIX="$HOME/.local/share/mamba"
    eval "$("$MAMBA_EXE" shell hook --shell zsh --root-prefix "$MAMBA_ROOT_PREFIX")"
fi

# --- Shell integrations -------------------------------------------------------

# zsh reads .zshrc only in interactive shells, so no -o interactive guards here
# completion system first (zsh-completions ships into site-functions, on fpath by default)
autoload -Uz compinit && compinit -d "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"

# Tab-completion: case-insensitive + -/_ interchangeable (readline vars in bash, built-in in fish)
zstyle ':completion:*' matcher-list 'm:{a-zA-Z-_}={A-Za-z_-}'

# Interactive menu: immediate arrow-select list, grouped + colored (zsh builtins only)
zstyle ':completion:*' menu select
zstyle ':completion:*' group-name ''
zstyle ':completion:*' format ' -- %d --'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
setopt COMPLETE_IN_WORD ALWAYS_TO_END # complete from cursor inside word; cursor to end

command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"
[[ -r /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
[[ -r /usr/share/fzf/completion.zsh ]] && source /usr/share/fzf/completion.zsh

# atuin AFTER fzf: Ctrl-R AND Up → atuin, same behaviour as bash/fish (no diffs)
if command -v atuin >/dev/null 2>&1; then
    eval "$(atuin init zsh)"
    # Ctrl-P: atuin up-style search (emacs mode only — vi keymaps unused)
    bindkey '^P' atuin-up-search
fi

# Alt-C: cd directly (fzf's default widget stuffs 'builtin cd -- <dir>' into BUFFER ->
# visible command text + history pollution; fish cds directly)
if (( $+functions[__fzf_defaults] )); then
    fzf-cd-widget() {
        setopt localoptions pipefail no_aliases 2>/dev/null
        local dir
        dir=$(FZF_DEFAULT_OPTS=$(__fzf_defaults "--reverse --walker=dir,follow,hidden --scheme=path" "${FZF_ALT_C_OPTS-} +m") \
            FZF_DEFAULT_OPTS_FILE='' $(__fzfcmd) < /dev/tty) || { zle redisplay; return 1 }
        [[ -z "$dir" ]] && { zle redisplay; return 0 }
        builtin cd -- "$dir" || return
        zle reset-prompt
    }
    zle -N fzf-cd-widget
    bindkey -M emacs '\ec' fzf-cd-widget
fi

[[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#6C7086" # catppuccin overlay0, fish-grey

[[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
