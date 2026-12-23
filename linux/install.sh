#!/usr/bin/env bash

script_path=$(cd -- "$(dirname -- "${BASH_SOURCE[-1]}")" &>/dev/null && pwd)
source "${script_path}/scripts/.bash_common"

# --- Consts -------------------------------------------------------------------

DOT_ROOT=$(cd -- "${script_path}/.." && pwd)
DOT_CONFIGS="${DOT_ROOT}/configs"
DOT_ASSETS="${script_path}/../assets"
DOT_LINUX_ASSETS="${script_path}/assets"

HOME_CONFIG="$HOME/.config"
mkdir -p "${HOME_CONFIG}"

git_dir=$(git -C "$script_path" rev-parse --absolute-git-dir 2>/dev/null)
attributes_file="${git_dir:+${git_dir}/info/attributes}"

# Registers a clean filter: add_filter NAME PATH CLEAN_CMD (PATH relative to the repo root).
# Clean filters only change what gets committed; the working file keeps machine-local values.
add_filter() {
    [[ -n "$git_dir" ]] || { log_warn "Not a git repository - filter $1 NOT registered"; return 1; }
    local attribute="$2 filter=$1"
    mkdir -p "$(dirname "$attributes_file")"
    touch "$attributes_file"
    grep -Fqx -- "$attribute" "$attributes_file" || printf '%s\n' "$attribute" >>"$attributes_file"
    git -C "$script_path" config --local "filter.$1.clean" "$3"
    git -C "$script_path" config --local "filter.$1.required" true
}

# Undoes add_filter: remove_filter NAME PATH
remove_filter() {
    [[ -n "$git_dir" ]] || return 0
    local attribute="$2 filter=$1"
    if [[ -f "$attributes_file" ]] && grep -qxF -- "$attribute" "$attributes_file"; then
        grep -vxF -- "$attribute" "$attributes_file" >"${attributes_file}.tmp"
        mv "${attributes_file}.tmp" "$attributes_file"
    fi
    git -C "$script_path" config --local --remove-section "filter.$1" 2>/dev/null || true
}

# --- Actions ------------------------------------------------------------------

# Copy into a system path; skips when unchanged, keeps a numbered backup (file.~1~) otherwise
sys_copy() {
    cmp -s "$1" "$2" && return 0
    sudo cp --backup=numbered "$1" "$2"
}

# Symlink $1 -> $2, creating parent dirs. -n replaces an existing dir link instead of nesting into it.
# A real file/dir in the way (fresh install, or an app that saves by rename and breaks the link) moves
# to a single $2.bak slot, replaced on each move so reruns never pile up backups. Identical files
# are just replaced; a real dir always moves, since ln would otherwise nest the link inside it.
link() {
    mkdir -p "$(dirname "$2")" || return
    if [[ -e "$2" && ! -L "$2" ]] && ! cmp -s "$1" "$2" 2>/dev/null; then
        rm -rf "$2.bak" && mv "$2" "$2.bak" || return
        log_warn "Existing ${2/#$HOME/\~} moved to ${2/#$HOME/\~}.bak"
    fi
    ln -srfn "$1" "$2"
}

# Reads "src dst" lines from stdin: src relative to the repo, dst relative to $HOME.
link_table() {
    local src dst
    while read -r src dst; do
        [[ -z "${src}" || "${src}" == \#* ]] && continue
        link "${DOT_ROOT}/${src}" "$HOME/${dst}"
    done
}

link_config_files() {

    log_header "Linking - Configs"

    link_table <<'TABLE'

# Shell
linux/.fishrc                                        .config/fish/config.fish
linux/.bashrc                                        .bashrc
linux/.bash_profile                                  .bash_profile
linux/.zshrc                                         .zshrc
configs/ghostty.conf                                 .config/ghostty/config
configs/boo-cursor.glsl                              .config/ghostty/boo-cursor.glsl
configs/alacritty.toml                               .config/alacritty/alacritty.toml
configs/tmux/tmux.conf                               .config/tmux/tmux.conf
configs/atuin/config.toml                            .config/atuin/config.toml
configs/atuin/themes/catppuccin-mocha-mauve.toml     .config/atuin/themes/catppuccin-mocha-mauve.toml

# Dev env
configs/helix/config.toml                            .config/helix/config.toml
configs/helix/languages.toml                         .config/helix/languages.toml
configs/helix/theme.toml                             .config/helix/themes/bretema.toml
configs/.gitconfig                                   .gitconfig
configs/.gitignore                                   .gitignore
configs/.gdbinit                                     .gdbinit
configs/.clang-format                                .clang-format

# Apps
configs/flameshot.ini                                .config/flameshot/flameshot.ini
configs/copyq/copyq.conf                             .config/copyq/copyq.conf
configs/copyq/copyq-commands.ini                     .config/copyq/copyq-commands.ini
configs/copyq/themes/catppuccin-mocha.ini            .config/copyq/themes/catppuccin-mocha.ini
linux/assets/autostart/copyq.desktop                 .config/autostart/copyq.desktop
configs/lazygit/config.yml                           .config/lazygit/config.yml
configs/glow/themes/catppuccin-mocha.json            .config/glow/themes/catppuccin-mocha.json
configs/hunk/config.toml                             .config/hunk/config.toml
configs/mpv/mpv.conf                                 .config/mpv/mpv.conf
configs/obs-studio/global.ini                        .config/obs-studio/global.ini
configs/obs-studio/user.ini                          .config/obs-studio/user.ini
configs/obs-studio/basic/profiles/Untitled/basic.ini .config/obs-studio/basic/profiles/Untitled/basic.ini
configs/obs-studio/basic/scenes/Untitled.json        .config/obs-studio/basic/scenes/Untitled.json
configs/obs-studio/basic/profiles/Screencast/basic.ini          .config/obs-studio/basic/profiles/Screencast/basic.ini
configs/obs-studio/basic/profiles/Screencast/recordEncoder.json .config/obs-studio/basic/profiles/Screencast/recordEncoder.json
configs/obs-studio/basic/scenes/Screencast.json                 .config/obs-studio/basic/scenes/Screencast.json
configs/obs-studio/basic/profiles/VHS_Captura/basic.ini         .config/obs-studio/basic/profiles/VHS_Captura/basic.ini
configs/obs-studio/basic/profiles/VHS_Captura/recordEncoder.json .config/obs-studio/basic/profiles/VHS_Captura/recordEncoder.json
configs/obs-studio/basic/scenes/VHS.json                        .config/obs-studio/basic/scenes/VHS.json
configs/obs-studio/scripts/vhs2mp4.sh                .local/bin/vhs2mp4
configs/obs-studio/scripts/trimblack.sh              .local/bin/trimblack
configs/zentabs.toml                                 .config/zentabs/rules.toml
configs/yazi/yazi.toml                               .config/yazi/yazi.toml
configs/yazi/keymap.toml                             .config/yazi/keymap.toml
configs/yazi/themes/theme.toml                       .config/yazi/theme.toml
configs/qtcreator/themes/monokai_dark.xml            .config/QtProject/qtcreator/styles/monokai_dark_t.xml
configs/qtcreator/themes/gruvbox_dark.xml            .config/QtProject/qtcreator/styles/gruvbox_dark_t.xml
configs/qtcreator/themes/catppuccin_latte.xml        .config/QtProject/qtcreator/styles/catppuccin_latte_t.xml

# Claude Code
configs/claude/CLAUDE.md                             .claude/CLAUDE.md
configs/agent-rules.md                               .claude/AGENTS.md
configs/claude/settings.json                         .claude/settings.json
configs/claude/keybindings.json                      .claude/keybindings.json
configs/claude/bin                                   .claude/bin
configs/claude/output-styles                         .claude/output-styles
configs/claude/skills/gen-short-commit              .claude/skills/gen-short-commit
configs/claude/skills/ticket                        .claude/skills/ticket
configs/claude/skills/update-dashboard              .claude/skills/update-dashboard
configs/claude/skills/vault                         .claude/skills/vault

# Open Code
configs/agent-rules.md                               .config/opencode/AGENTS.md
configs/opencode/opencode.jsonc                      .config/opencode/opencode.jsonc
configs/opencode/cli.json                            .config/opencode/cli.json
configs/opencode/themes/catppuccin-transparent.json  .config/opencode/themes/catppuccin-transparent.json
configs/opencode/commands                            .config/opencode/commands
configs/opencode/agents                              .config/opencode/agents
configs/opencode/plugins                             .config/opencode/plugins

# Env vars (session-wide only; shell vars live in linux/scripts/profile/exports)
linux/assets/env/10-qt.conf                          .config/environment.d/10-qt.conf
linux/assets/env/10-ssh.conf                         .config/environment.d/10-ssh.conf

# Desktop
linux/assets/xdg-desktop-portal/portals.conf         .config/xdg-desktop-portal/portals.conf
linux/assets/gtk/gtk-3.0/settings.ini                .config/gtk-3.0/settings.ini
linux/assets/gtk/gtk-4.0/settings.ini                .config/gtk-4.0/settings.ini

# Input
linux/assets/solaar/rules.yaml                       .config/solaar/rules.yaml
linux/assets/solaar/config.yaml                      .config/solaar/config.yaml
linux/assets/solaar/solaar.desktop                   .config/autostart/solaar.desktop

# User services
linux/assets/systemd/agents-sync.service             .config/systemd/user/agents-sync.service
linux/assets/systemd/agents-sync.timer               .config/systemd/user/agents-sync.timer
TABLE

    #... per-file so themes/queries installed by other means are kept
    for theme_file in "${DOT_CONFIGS}/helix/themes/"*.toml; do
        link "${theme_file}" "${HOME_CONFIG}/helix/themes/$(basename "${theme_file}")"
    done
    for queries_dir in "${DOT_CONFIGS}/helix/runtime/queries/"*/; do
        link "${queries_dir}" "${HOME_CONFIG}/helix/runtime/queries/$(basename "${queries_dir}")"
    done

    # --- Extras ---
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

    # --- Environment ---
    log_header "Copying - System env"
    sys_copy "$DOT_LINUX_ASSETS/etc/environment" "/etc/environment"

    # --- GNOME ---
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
        sys_copy "$DOT_LINUX_ASSETS/pam/login" /etc/pam.d/login
        log_warn "/etc/pam.d/login replaced (backup: /etc/pam.d/login.~N~). Test a TTY login before logging out."
    fi

    # --- Input Management ---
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
        sys_copy "$DOT_LINUX_ASSETS/keyd/default.conf" /etc/keyd/default.conf
        sudo systemctl enable --now keyd.service
        #... applies config changes to the running daemon; a no-op restart would wait for a reboot
        sudo keyd reload
    else
        log_warn "keyd not installed yet (run -i) — Caps-2-Esc skipped"
    fi

    # drm-colortemp
    log_info "DRM ColorTemp"
    sudo mkdir -p /etc/default
    sys_copy "$DOT_LINUX_ASSETS/drm-colortemp/drm-colortemp.conf" /etc/default/drm-colortemp.conf
    sudo systemctl enable drm-colortemp.service
    sudo systemctl restart drm-colortemp.service

    # --- Wallpapers ---
    log_header "Linking Wallpapers"

    wallpapers_dir="/usr/share/wallpapers/bretema"
    if [[ -d "${wallpapers_dir}" ]]; then
        sudo rm -rf "${wallpapers_dir}"
    fi
    sudo mkdir -p "$wallpapers_dir"
    sudo cp -r "$DOT_ASSETS/wallpapers/." "${wallpapers_dir}"
    log_info "Available at: $wallpapers_dir"

    # --- Cosmic ---
    log_header "Linking Cosmic Settings"

    link "$DOT_LINUX_ASSETS/cosmic" "${HOME_CONFIG}/cosmic"
}

#... one listing per manager, not one query per line: ~300 'paru -Q' calls took minutes of silence
# collect_packages LIST_FILE LIST_INSTALLED_CMD SANITIZE [INVERT]: missing packages, or installed ones with INVERT=1
collect_packages() {
    local list_file=$1 list_cmd=$2 sanitize=$3 invert=${4:-0}
    local -A installed=()
    local name line pkg result=()

    while IFS= read -r name; do installed[$name]=1; done < <($list_cmd 2>/dev/null)
    while IFS= read -r line; do
        [[ $line != \#* ]] || continue
        pkg=${line//$sanitize/}
        [[ -n $pkg ]] || continue
        [[ -n ${installed[$pkg]} ]] && ((invert)) && result+=("$pkg")
        [[ -z ${installed[$pkg]} ]] && ((!invert)) && result+=("$pkg")
    done <"$list_file"

    echo "${result[@]}"
}

pnpm_list() { pnpm list -g --depth=0 --parseable | sed -n 's|.*/node_modules/||p'; }
flatpak_list() { flatpak list --columns=application; }

install_packages() {
    log_header "Installing packages"

    log_header "-- Pacman"
    _pkgs=($(collect_packages "$script_path/pacman_install.conf" "pacman -Qq" "[^a-zA-Z0-9_-]"))
    if ((${#_pkgs[@]})); then paru -S $paru_confirm --skipreview "${_pkgs[@]}"; fi

    log_header "-- Flatpak"
    _pkgs=($(collect_packages "$script_path/flatpak_install.conf" "flatpak_list" "[^a-zA-Z0-9._-]"))
    if ((${#_pkgs[@]})); then flatpak -y install --system flathub "${_pkgs[@]}"; fi

    log_header "-- Pnpm"
    _pkgs=($(collect_packages "$script_path/pnpm_install.conf" "pnpm_list" "[^a-zA-Z0-9@\/._-]"))
    if ((${#_pkgs[@]})); then pnpm add -g "${_pkgs[@]}"; fi
}

remove_packages() {
    log_header "Removing packages"

    _pkgs=($(collect_packages "$script_path/pacman_remove.conf" "pacman -Qq" "[^a-zA-Z0-9_-]" 1))
    if ((${#_pkgs[@]})); then paru -Rns $paru_confirm "${_pkgs[@]}"; fi

    _pkgs=($(collect_packages "$script_path/flatpak_remove.conf" "flatpak_list" "[^a-zA-Z0-9._-]" 1))
    if ((${#_pkgs[@]})); then flatpak -y uninstall "${_pkgs[@]}"; fi
    flatpak uninstall --unused -y

    _pkgs=($(collect_packages "$script_path/pnpm_remove.conf" "pnpm_list" "[^a-zA-Z0-9@\/._-]" 1))
    if ((${#_pkgs[@]})); then pnpm remove -g "${_pkgs[@]}"; fi
}

system_update() {
    log_header "Updating system"
    paru $paru_confirm -Syu
    flatpak update -y
}

configure_git_filters() {
    log_header "Configuring Git filters"

    #... Solaar: per-machine cookie and device unit ids (entries still match by model on a new machine)
    add_filter solaar-ids linux/assets/solaar/config.yaml \
        "sed -E '/^[[:space:]]*(_config_cookie|_unitId):/d'" || return
    remove_filter solaar-cookie linux/assets/solaar/config.yaml

    #... COSMIC screenshot: keep the committed last_rectangle
    local rectangle_command
    printf -v rectangle_command 'python3 %q %%f' "${DOT_LINUX_ASSETS}/git_filters/cosmic_rectangle_clean.py"
    add_filter cosmic-rectangle linux/assets/cosmic/com.system76.CosmicPortal/v1/screenshot "$rectangle_command"

    log_info "Git filters config done."
}

macbook_keyboard_setup() {
    local action="$1"
    case "$action" in
    enable | disable) ;;
    *)
        log_error "Unknown action '${action}' (enable|disable)"
        return 1
        ;;
    esac
    log_header "MacBook keyboard - ${action}"

    local hw_model=$(cat /sys/class/dmi/id/product_name 2>/dev/null)
    local xkb_rel="linux/assets/cosmic/com.system76.CosmicComp/v1/xkb_config"
    local xkb_file="${DOT_ROOT}/${xkb_rel}"
    local fn_param="/sys/module/hid_apple/parameters/swap_fn_leftctrl"

    if [[ "$action" == "enable" && "$hw_model" != *MacBook* && "$hw_model" != *Apple* ]]; then
        log_warn "Not a MacBook/Apple machine (${hw_model:-unknown}) - skipped"
        return 1
    fi

    if [[ "$action" == "enable" ]]; then

        #... Fn <-> Left Ctrl (hid-apple: runtime now, persistent on boot)

        if [[ -e "$fn_param" ]]; then
            echo 1 | sudo tee "$fn_param" >/dev/null
            sys_copy "$DOT_LINUX_ASSETS/modprobe/90-macbook-keyboard.conf" /etc/modprobe.d/90-macbook-keyboard.conf
            log_info "Fn/Ctrl swap enabled (hid_apple.swap_fn_leftctrl=1)"
        else
            log_warn "hid_apple.swap_fn_leftctrl not available - Fn/Ctrl swap skipped"
        fi

        #... Alt/Win swap + AltGr on right cmd (COSMIC xkb, needs relogin)

        sed -i -E 's|^[[:space:]]*options:.*|    options: Some("altwin:swap_alt_win,lv3:rwin_switch"),|' "$xkb_file"
        log_info "XKB Alt/Win swap enabled"

        #... Git filter : keep machine-local options out of commits

        add_filter xkb-macbook "$xkb_rel" "sed -E 's|^[[:space:]]*options:.*|    options: None,|'" &&
            log_info "Git filter xkb-macbook registered"

        log_info "Done. Relogin to load new xkb options."

    else

        #... Fn <-> Left Ctrl revert

        [[ -e "$fn_param" ]] && echo 0 | sudo tee "$fn_param" >/dev/null
        sudo rm -f "/etc/modprobe.d/90-macbook-keyboard.conf"
        log_info "Fn/Ctrl swap reverted"

        #... Xkb options revert

        sed -i -E 's|^[[:space:]]*options:.*|    options: None,|' "$xkb_file"
        log_info "XKB options reverted"

        #... Git filter removal

        remove_filter xkb-macbook "$xkb_rel"
        log_info "Git filter xkb-macbook removed"

        log_info "Done. Relogin to load reverted xkb options."
    fi
}

# --- Parse Args ---------------------------------------------------------------

#! Help

usage() {
    show_help <<EOF
Usage: ${script_name} [options]

Manage configs and system apps, themes...

Options:
  -d | --remove            Remove discarded packages
  -u | --update            System update
  -i | --install           Install packages / apps
  -l | --links             Link configs / themes
       --sync              Run -d, -u, -i, and -l in sequence
       --all               Run --sync and --set-git-filters

  --set-git-filters        Configure local Git filters *1

  --mbkb-enable            MacBook keyboard : fn/ctrl swap, alt/win xkb, git filter *2
  --mbkb-disable           Revert MacBook keyboard setup

  --confirm-pacman         Prompt before each package action (removes --noconfirm)

  -h | --help              Show this message

 [*1]
      - Solaar     : Do not sync config_cookie and device unit ids.
      - Screenshot : Do not sync last_rectangle.

 [*2]
      - Swaps physical Fn with Left Ctrl (hid_apple.swap_fn_leftctrl).
      - Enables altwin:swap_alt_win,lv3:rwin_switch on COSMIC (es layout).
      - Registers xkb-macbook Git filter (commits options: None).
EOF
}

#! Defaults

do_remove=false
do_update=false
do_install=false
do_links=false
do_filters=false
do_mbkb=""
confirm_pacman=false

#! Process options

while [[ "${#}" > 0 ]]; do
    case "${1}" in

    -d | --remove) shift && do_remove=true ;;
    -u | --update) shift && do_update=true ;;
    -i | --install) shift && do_install=true ;;
    -l | --links) shift && do_links=true ;;
    --sync) shift && do_remove=true && do_update=true && do_install=true && do_links=true ;;
    --all) shift && do_remove=true && do_update=true && do_install=true && do_links=true && do_filters=true ;;

    --set-git-filters) shift && do_filters=true ;;

    --mbkb-enable) shift && do_mbkb="enable" ;;
    --mbkb-disable) shift && do_mbkb="disable" ;;

    --confirm-pacman) shift && confirm_pacman=true ;;

    -h | --help) usage && exit 0 ;;
    --) shift && break ;;

    *) break ;;

    esac
done

# --- Execution ----------------------------------------------------------------

paru_confirm="--noconfirm"
[[ $confirm_pacman == true ]] && paru_confirm=""

exit_code=0

is_cmd "paru" || sudo pacman -S paru
is_cmd "flatpak" || sudo pacman -S flatpak

# ERR (inherited by functions via -E) flags any failing command inside a step, not only its last one.
# Commands tested by if/&&/|| don't fire it, so guards like `[[ -d x ]] && ...` stay quiet.
step_failed=0
set -E
trap 'step_failed=1' ERR
step() {
    step_failed=0
    "$@"
    if ((step_failed)); then
        log_error "'$*' had failures (see output above)"
        exit_code=1
    fi
    return 0
}

[[ "${do_remove}" == "true" ]] && step remove_packages
[[ "${do_update}" == "true" ]] && step system_update
[[ "${do_install}" == "true" ]] && step install_packages
[[ "${do_links}" == "true" ]] && step link_config_files
[[ "${do_filters}" == "true" ]] && step configure_git_filters
[[ -n "${do_mbkb}" ]] && step macbook_keyboard_setup "${do_mbkb}"

exit "${exit_code}"
