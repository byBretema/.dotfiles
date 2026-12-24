# Sourced by install.sh.

# Copy into a system path; skips when unchanged, keeps a numbered backup (file.~1~) otherwise
sys_copy() {
    cmp -s "$1" "$2" && return 0
    sudo cp --backup=numbered "$1" "$2"
}

#... third-party code runs from these clones, so it stays on a reviewed commit; bump the sha by hand
pinned_clone() {
    local url=$1 dir=$2 sha=$3 behind
    [[ -d "$dir/.git" ]] || git clone -q "$url" "$dir" || return
    git -C "$dir" fetch -q origin || { log_warn "$(basename "$dir"): fetch failed, keeping current checkout"; return; }
    git -C "$dir" -c advice.detachedHead=false checkout -q "$sha" || return
    behind=$(git -C "$dir" rev-list --count "$sha..origin/HEAD")
    ((behind)) && log_warn "$(basename "$dir"): pin is $behind commits behind upstream ($url)"
    return 0
}

setup_extras() {
    log_header "Setup - Extras"

    log_info "Tmux plugins"
    pinned_clone "https://github.com/tmux-plugins/tpm" "${HOME_CONFIG}/tmux/plugins/tpm" e261deb1b47614eed3400089ce7197dc68acc4eb

    log_info "GDB dashboard"
    pinned_clone "https://github.com/cyrus-and/gdb-dashboard" "$HOME/.local/share/gdb-dashboard" 7b9b1260a8b3e9dd57b6cbf302bdfba71cec4014

    log_info "Yazi packages"
    mkdir -p "${HOME_CONFIG}/yazi/flavors"
    #... add fails when already present, so it can't gate the install
    for pkg in flavors:catppuccin-mocha plugins:piper plugins:toggle-pane; do
        ya pkg add "yazi-rs/${pkg}" &>/dev/null || true
    done
    #... install prints a banner per package; keep its output only for errors
    if ya_out=$(ya pkg install 2>&1); then ya pkg list; else log_warn "ya pkg install failed:"; echo "$ya_out"; fi

    log_info "Atuin"
    if is_cmd "atuin"; then
        #... seed the DB once from bash/zsh/fish history files (import is idempotent, empty DB = first run)
        atuin_db="${XDG_DATA_HOME:-$HOME/.local/share}/atuin/history.db"
        if [[ ! -f "${atuin_db}" ]]; then
            atuin import auto && log_info "History imported into ${atuin_db}"
        fi
        #... sync needs credentials -> stays manual
        log_info "Sync: run 'atuin register' (first machine) or 'atuin login' (others)"
    else
        log_warn "atuin not installed yet (run -i) — config linked, import skipped"
    fi

    log_info "Agents sync"
    systemctl --user daemon-reload
    systemctl --user enable --now agents-sync.timer

    log_info "Claude Code MCP"
    #... user-scope MCP lives in ~/.claude.json (machine state), so it's registered, not linked
    if is_cmd "claude" && is_cmd "obscura"; then
        claude mcp get obscura &>/dev/null || claude mcp add -s user obscura -- obscura mcp
    else
        log_warn "claude or obscura not installed yet (run -i) — MCP registration skipped"
    fi
}

setup_env() {
    log_header "Copying - System env"
    sys_copy "$DOT_SYSTEM/etc/environment" "/etc/environment"
}

setup_gnome() {
    log_header "Setup - Gnome fixes"

    #... Keyring: the socket starts the daemon (secrets + pkcs11) on demand and PAM unlocks it at
    #... login, so no autostart entries. Unmask first: it was masked to /dev/null when using gcr-ssh-agent only.
    if [[ -L "${HOME}/.config/systemd/user/gnome-keyring-daemon.socket" ]]; then
        rm "${HOME}/.config/systemd/user/gnome-keyring-daemon.socket"
        systemctl --user daemon-reload 2>/dev/null || true
    fi
    systemctl --user enable gnome-keyring-daemon.socket

    #... SSH agent: 10-ssh.conf points SSH_AUTH_SOCK at gcr's socket, which only exists while this unit runs
    systemctl --user enable --now gcr-ssh-agent.socket

    #... PAM unlock: login service holds user session via greetd (Service=login)
    if ! grep -q "pam_gnome_keyring.so" /etc/pam.d/login 2>/dev/null; then
        sys_copy "$DOT_SYSTEM/etc/pam.d/login" /etc/pam.d/login
        log_warn "/etc/pam.d/login replaced (backup: /etc/pam.d/login.~N~). Test a TTY login before logging out."
    fi
}

setup_input() {
    log_header "Setup - Input management"

    # Caps: tap = Esc, hold = Ctrl
    # ! Symlinks could fail at boot-time so copy the files is the best approach here
    log_info "Caps-2-Esc (keyd)"

    #... the interception-tools setup this replaced left a unit in /etc that outlives its package
    if [[ -f /etc/systemd/system/udevmon.service ]]; then
        sudo systemctl disable --now udevmon.service
        sudo rm -f /etc/systemd/system/udevmon.service /etc/udevmon.yaml
        sudo systemctl daemon-reload
    fi

    if is_cmd "keyd"; then
        sudo mkdir -p /etc/keyd
        sys_copy "$DOT_SYSTEM/etc/keyd/default.conf" /etc/keyd/default.conf
        sudo systemctl enable --now keyd.service
        #... applies config changes to the running daemon; a no-op restart would wait for a reboot
        sudo keyd reload
    else
        log_warn "keyd not installed yet (run -i) — Caps-2-Esc skipped"
    fi

    # drm-colortemp
    log_info "DRM ColorTemp"
    sudo mkdir -p /etc/default
    sys_copy "$DOT_SYSTEM/etc/default/drm-colortemp.conf" /etc/default/drm-colortemp.conf
    sudo systemctl enable drm-colortemp.service
    sudo systemctl restart drm-colortemp.service
}

setup_wallpapers() {
    log_header "Copying - Wallpapers"

    local wallpapers_dir="/usr/share/wallpapers/bretema"
    if ! diff -rq "$DOT_ASSETS/wallpapers" "$wallpapers_dir" &>/dev/null; then
        sudo rm -rf "$wallpapers_dir"
        sudo mkdir -p "$wallpapers_dir"
        sudo cp -r "$DOT_ASSETS/wallpapers/." "$wallpapers_dir"
    fi
    log_info "Available at: $wallpapers_dir"
}

setup_system() {
    setup_extras
    setup_env
    setup_gnome
    setup_input
    setup_wallpapers
}
