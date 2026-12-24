#!/usr/bin/env bash

script_path=$(cd -- "$(dirname -- "${BASH_SOURCE[-1]}")" &>/dev/null && pwd)
source "${script_path}/scripts/common.bash"

# --- Consts -------------------------------------------------------------------

DOT_ROOT=$(cd -- "${script_path}/.." && pwd)
DOT_CONFIGS="${DOT_ROOT}/configs"
DOT_ASSETS="${DOT_ROOT}/assets"
DOT_SYSTEM="${script_path}/system"

HOME_CONFIG="$HOME/.config"
mkdir -p "${HOME_CONFIG}"

# --- Actions ------------------------------------------------------------------

for part in links setup packages filters macbook; do
    source "${script_path}/install/${part}.sh"
done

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
  -l | --links             Link configs into \$HOME (no sudo, no network)
  -s | --setup             System files, services, plugins, wallpapers
       --sync              Run -d, -u, -i, -l and -s in sequence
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
do_setup=false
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
    -s | --setup) shift && do_setup=true ;;
    --sync) shift && do_remove=true && do_update=true && do_install=true && do_links=true && do_setup=true ;;
    --all) shift && do_remove=true && do_update=true && do_install=true && do_links=true && do_setup=true && do_filters=true ;;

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

if [[ "${do_remove}${do_update}${do_install}" == *true* ]]; then
    is_cmd "paru" || sudo pacman -S paru
    is_cmd "flatpak" || sudo pacman -S flatpak
fi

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
[[ "${do_setup}" == "true" ]] && step setup_system
[[ "${do_filters}" == "true" ]] && step configure_git_filters
[[ -n "${do_mbkb}" ]] && step macbook_keyboard_setup "${do_mbkb}"

exit "${exit_code}"
