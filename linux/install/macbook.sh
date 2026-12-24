# Sourced by install.sh.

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
    local xkb_rel="configs/cosmic/com.system76.CosmicComp/v1/xkb_config"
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
            sys_copy "$DOT_SYSTEM/etc/modprobe.d/90-macbook-keyboard.conf" /etc/modprobe.d/90-macbook-keyboard.conf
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
