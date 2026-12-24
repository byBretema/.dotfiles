# Sourced by install.sh.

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
    _pkgs=($(collect_packages "$script_path/packages/pacman_install.conf" "pacman -Qq" "[^a-zA-Z0-9_-]"))
    if ((${#_pkgs[@]})); then paru -S $paru_confirm --skipreview "${_pkgs[@]}"; fi

    log_header "-- Flatpak"
    _pkgs=($(collect_packages "$script_path/packages/flatpak_install.conf" "flatpak_list" "[^a-zA-Z0-9._-]"))
    if ((${#_pkgs[@]})); then flatpak -y install --system flathub "${_pkgs[@]}"; fi

    log_header "-- Pnpm"
    _pkgs=($(collect_packages "$script_path/packages/pnpm_install.conf" "pnpm_list" "[^a-zA-Z0-9@\/._-]"))
    if ((${#_pkgs[@]})); then pnpm add -g "${_pkgs[@]}"; fi
}

remove_packages() {
    log_header "Removing packages"

    _pkgs=($(collect_packages "$script_path/packages/pacman_remove.conf" "pacman -Qq" "[^a-zA-Z0-9_-]" 1))
    if ((${#_pkgs[@]})); then paru -Rns $paru_confirm "${_pkgs[@]}"; fi

    _pkgs=($(collect_packages "$script_path/packages/flatpak_remove.conf" "flatpak_list" "[^a-zA-Z0-9._-]" 1))
    if ((${#_pkgs[@]})); then flatpak -y uninstall "${_pkgs[@]}"; fi
    flatpak uninstall --unused -y

    _pkgs=($(collect_packages "$script_path/packages/pnpm_remove.conf" "pnpm_list" "[^a-zA-Z0-9@\/._-]" 1))
    if ((${#_pkgs[@]})); then pnpm remove -g "${_pkgs[@]}"; fi
}

system_update() {
    log_header "Updating system"
    paru $paru_confirm -Syu
    flatpak update -y
}
