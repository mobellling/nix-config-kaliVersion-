#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

readonly account=${2:-${SUDO_USER:-$(id -un)}}
readonly session_id=coffee-roadtrip
readonly session_file=/usr/share/wayland-sessions/coffee-roadtrip.desktop
readonly config_file=/etc/lightdm/lightdm.conf.d/90-coffee-roadtrip.conf
readonly profile_file=/etc/profile.d/95-coffee-roadtrip-xfce-tty1.sh
readonly vt_file=/etc/lightdm/lightdm.conf.d/91-coffee-roadtrip-tty4.conf
readonly getty_file=/etc/systemd/system/getty@tty4.service.d/90-coffee-roadtrip.conf
[[ $account =~ ^[a-zA-Z_][a-zA-Z0-9_.-]*$ ]] || { printf '%s\n' 'Specify a regular login account.' >&2; exit 1; }
account_entry=$(getent passwd "$account") || { printf 'Account %s is missing.\n' "$account" >&2; exit 1; }
IFS=: read -r _ _ account_uid _ _ account_home _ <<< "$account_entry"
[[ $account_uid =~ ^[0-9]+$ && $account_uid -ne 0 && $account_home =~ ^/[a-zA-Z0-9/_.-]+$ ]]
readonly launcher="$account_home/.local/bin/coffee-roadtrip"
readonly xfce_launcher="$account_home/.local/bin/xfce-tty1"

print_session() {
    printf '%s\n' '[Desktop Entry]' 'Name=Coffee Roadtrip (Hyprland)' 'Type=Application'
    printf 'Exec=%s --lightdm\nTryExec=%s\n' "$launcher" "$launcher"
}

print_config() {
    printf '%s\n' '# Managed by coffee-roadtrip-autologin.sh' '[Seat:seat0]'
    printf 'autologin-user=%s\nautologin-session=%s\nautologin-user-timeout=0\n' "$account" "$session_id"
}

print_vt() {
    printf '%s\n' '# Managed by coffee-roadtrip-autologin.sh' '[LightDM]' 'minimum-vt=4'
}

print_getty() {
    printf '%s\n' '# Managed by coffee-roadtrip-autologin.sh' '[Unit]' "ConditionPathExists=!$vt_file"
}

print_profile() {
    cat <<PROFILE
# Managed by coffee-roadtrip-autologin.sh
case \$- in
    *i*)
        if [ -z "\${DISPLAY:-}\${WAYLAND_DISPLAY:-}" ] &&
           [ "\$(/usr/bin/id -un)" = $account ] &&
           [ "\$(/usr/bin/tty)" = /dev/tty1 ] &&
           [ -x $xfce_launcher ]; then
            $xfce_launcher || printf '%s\n' 'Xfce exited. The tty1 shell is available.' >&2
        fi
        ;;
esac
PROFILE
}

same_file() {
    [[ -f $1 && ! -L $1 ]] && cmp -s -- "$1" <("$2")
}

check_vt() {
    local effective
    effective=$(lightdm --show-config "$@" 2>&1) || { printf '%s\n' "$effective" >&2; return 1; }
    awk '
        /^[[:space:]]*\[/ {in_lightdm = ($0 ~ /\[LightDM\]/)}
        in_lightdm && $2 == "minimum-vt=4" {found = 1}
        END {exit !found}
    ' <<< "$effective"
}

check_effective() {
    local effective key
    effective=$(lightdm --show-config "$@" 2>&1) || { printf '%s\n' "$effective" >&2; return 1; }
    for key in "autologin-user=$account" "autologin-session=$session_id" 'autologin-user-timeout=0'; do
        if ! awk -v target="$key" '
            /^[[:space:]]*\[/ {in_seat = ($0 ~ /\[Seat:seat0\]/)}
            in_seat && $2 == target {found = 1}
            END {exit !found}
        ' <<< "$effective"; then
            printf 'LightDM did not read %s under [Seat:seat0].\n' "$key" >&2
            return 1
        fi
    done
}

publish() {
    local source=$1 destination=$2 temporary
    temporary=$(mktemp -- "$destination.XXXXXX")
    if ! install -m 644 -- "$source" "$temporary" || ! mv -T -- "$temporary" "$destination"; then
        rm -f -- "$temporary"
        return 1
    fi
}

action=${1:---enable}
case $action in
    --preview)
        print_session
        printf '\n'
        print_config
        printf '\n'
        print_profile
        ;;
    --check)
        same_file "$session_file" print_session && same_file "$config_file" print_config && check_effective || {
            printf '%s\n' 'Coffee Roadtrip autologin is not active in LightDM configuration.' >&2
            exit 1
        }
        printf '%s\n' 'LightDM is configured to start Coffee Roadtrip automatically.'
        ;;
    --check-tty1)
        if ! same_file "$profile_file" print_profile || [[ ! -x $xfce_launcher ]]; then
            printf '%s\n' 'Xfce is not configured to start after login on tty1.' >&2
            exit 1
        fi
        printf '%s\n' 'Xfce is configured to start after login on tty1.'
        ;;
    --check-tty4)
        if ! same_file "$vt_file" print_vt || ! same_file "$getty_file" print_getty || ! check_vt; then
            printf '%s\n' 'The tty4 reservation is not installed.' >&2
            exit 1
        fi
        printf '%s\n' 'tty4 is reserved for the first LightDM display.'
        ;;
    --enable|--enable-both|--disable|--disable-tty1)
        if (( EUID != 0 )); then
            printf '%s\n' 'Run this action with sudo in a regular system terminal.' >&2
            exit 1
        fi
        if [[ $action == --disable-tty1 ]]; then
            if [[ -e $profile_file || -L $profile_file ]]; then
                same_file "$profile_file" print_profile || { printf 'Refusing to remove %s.\n' "$profile_file" >&2; exit 1; }
                rm -- "$profile_file"
            fi
            printf '%s\n' 'Xfce no longer starts automatically after login on tty1.'
            exit 0
        fi
        if [[ $action == --disable ]]; then
            if [[ -e $config_file || -L $config_file ]]; then
                same_file "$config_file" print_config || { printf 'Refusing to remove %s.\n' "$config_file" >&2; exit 1; }
                rm -- "$config_file"
            fi
            printf '%s\n' 'Coffee Roadtrip autologin is disabled. The regular LightDM menu is available on next boot.'
            exit 0
        fi
        [[ $(systemctl get-default) == graphical.target ]]
        [[ $(systemctl show display-manager.service --property=Id --value) == lightdm.service ]]
        [[ -x $launcher ]]
        if [[ $action == --enable-both ]]; then
            [[ -x $xfce_launcher && -x /usr/bin/startx && -x /usr/bin/startxfce4 ]]
            if [[ -e $profile_file || -L $profile_file ]]; then
                same_file "$profile_file" print_profile || { printf 'Refusing to overwrite %s.\n' "$profile_file" >&2; exit 1; }
            fi
        fi
        for file in "$session_file" "$config_file"; do
            if [[ -e $file || -L $file ]]; then
                if [[ $file == "$session_file" ]]; then generator=print_session; else generator=print_config; fi
                same_file "$file" "$generator" || { printf 'Refusing to overwrite %s.\n' "$file" >&2; exit 1; }
            fi
        done

        stage=$(mktemp -d)
        trap 'rm -rf -- "$stage"' EXIT
        print_session > "$stage/coffee-roadtrip.desktop"
        print_config > "$stage/lightdm.conf"
        desktop-file-validate "$stage/coffee-roadtrip.desktop"
        check_effective --config="$stage/lightdm.conf"
        session_added=false
        config_added=false
        if [[ ! -f $session_file ]]; then
            publish "$stage/coffee-roadtrip.desktop" "$session_file"
            session_added=true
        fi
        if [[ ! -f $config_file ]]; then
            if ! publish "$stage/lightdm.conf" "$config_file"; then
                if $session_added; then rm -- "$session_file"; fi
                exit 1
            fi
            config_added=true
        fi
        if ! check_effective; then
            if $config_added; then rm -- "$config_file"; fi
            if $session_added; then rm -- "$session_file"; fi
            exit 1
        fi
        if [[ $action == --enable-both && ! -f $profile_file ]]; then
            print_profile > "$stage/xfce-tty1.sh"
            if ! sh -n "$stage/xfce-tty1.sh" || ! publish "$stage/xfce-tty1.sh" "$profile_file"; then
                if $config_added; then rm -- "$config_file"; fi
                if $session_added; then rm -- "$session_file"; fi
                exit 1
            fi
        fi
        printf '%s\n' 'Coffee Roadtrip will start automatically on the next boot.'
        if [[ $action == --enable-both ]]; then
            printf '%s\n' 'Ctrl+Alt+F1 opens tty1. After login, tty1 will start Xfce.'
        fi
        ;;
    --bind-tty4|--unbind-tty4)
        if (( EUID != 0 )); then
            printf '%s\n' 'Run this action with sudo in a regular system terminal.' >&2
            exit 1
        fi
        if [[ -e $vt_file || -L $vt_file ]]; then
            same_file "$vt_file" print_vt || { printf 'Refusing to change %s.\n' "$vt_file" >&2; exit 1; }
        fi
        if [[ -e $getty_file || -L $getty_file ]]; then
            same_file "$getty_file" print_getty || { printf 'Refusing to change %s.\n' "$getty_file" >&2; exit 1; }
        fi
        if [[ $action == --unbind-tty4 ]]; then
            rm -f -- "$vt_file" "$getty_file"
            systemctl daemon-reload
            printf '%s\n' 'The tty4 reservation is removed.'
            exit 0
        fi
        same_file "$session_file" print_session && same_file "$config_file" print_config && check_effective || {
            printf '%s\n' 'Enable Coffee Roadtrip autologin before reserving tty4.' >&2
            exit 1
        }
        stage=$(mktemp -d)
        trap 'rm -rf -- "$stage"' EXIT
        print_vt > "$stage/lightdm.conf"
        print_getty > "$stage/getty.conf"
        check_vt --config="$stage/lightdm.conf"
        mkdir -p -- "$(dirname -- "$getty_file")"
        getty_added=false
        vt_added=false
        if [[ ! -f $getty_file ]]; then
            publish "$stage/getty.conf" "$getty_file"
            getty_added=true
        fi
        if [[ ! -f $vt_file ]]; then
            if ! publish "$stage/lightdm.conf" "$vt_file"; then
                if $getty_added; then rm -- "$getty_file"; fi
                exit 1
            fi
            vt_added=true
        fi
        if ! check_vt || ! systemctl daemon-reload; then
            if $vt_added; then rm -- "$vt_file"; fi
            if $getty_added; then rm -- "$getty_file"; fi
            systemctl daemon-reload
            exit 1
        fi
        printf '%s\n' 'tty4 is reserved for the next LightDM boot.'
        ;;
    *) printf 'Usage: %s [--enable|--enable-both|--disable|--disable-tty1|--bind-tty4|--unbind-tty4|--preview|--check|--check-tty1|--check-tty4] [account]\n' "$0" >&2; exit 2 ;;
esac
