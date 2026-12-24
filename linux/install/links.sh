# Sourced by install.sh.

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
    link_table <"${script_path}/install/links.conf"

    #... per-file so themes/queries installed by other means are kept
    for theme_file in "${DOT_CONFIGS}/helix/themes/"*.toml; do
        link "${theme_file}" "${HOME_CONFIG}/helix/themes/$(basename "${theme_file}")"
    done
    for queries_dir in "${DOT_CONFIGS}/helix/runtime/queries/"*/; do
        link "${queries_dir}" "${HOME_CONFIG}/helix/runtime/queries/$(basename "${queries_dir}")"
    done
}
