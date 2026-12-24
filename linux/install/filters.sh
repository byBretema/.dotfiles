# Sourced by install.sh.

# common dir: git reads info/attributes from the main .git, also in a linked worktree
git_dir=$(git -C "$script_path" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
attributes_file="${git_dir:+${git_dir}/info/attributes}"

# Registers a clean filter: add_filter NAME PATH CLEAN_CMD (PATH relative to the repo root).
# Clean filters only change what gets committed; the working file keeps machine-local values.
add_filter() {
    [[ -n "$git_dir" ]] || { log_warn "Not a git repository - filter $1 NOT registered"; return 1; }
    local attribute="$2 filter=$1"
    mkdir -p "$(dirname "$attributes_file")"
    touch "$attributes_file"
    #... one path per filter: drop the line of a previous path, then add this one
    { grep -v " filter=$1\$" "$attributes_file" || true; printf '%s\n' "$attribute"; } >"${attributes_file}.tmp"
    mv "${attributes_file}.tmp" "$attributes_file"
    git -C "$script_path" config --local "filter.$1.clean" "$3"
    #... required also covers checkout: without a smudge, new worktrees and branch switches fail
    git -C "$script_path" config --local "filter.$1.smudge" cat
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

configure_git_filters() {
    log_header "Configuring Git filters"

    #... Solaar: per-machine cookie and device unit ids (entries still match by model on a new machine)
    add_filter solaar-ids configs/solaar/config.yaml \
        "sed -E '/^[[:space:]]*(_config_cookie|_unitId):/d'" || return
    remove_filter solaar-cookie configs/solaar/config.yaml

    #... COSMIC screenshot: keep the committed last_rectangle
    local rectangle_command
    printf -v rectangle_command 'python3 %q %%f' "${script_path}/install/cosmic_rectangle_clean.py"
    add_filter cosmic-rectangle configs/cosmic/com.system76.CosmicPortal/v1/screenshot "$rectangle_command"

    log_info "Git filters config done."
}
