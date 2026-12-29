# ****
# Autocomplete Red Dots
# ****
# ****
# diff
# ****
if command -v delta &> /dev/null; then
  function diff() { command diff -u "$@" | delta; }
fi

# ****
# Cheatsheets
# ****
function cheat() {
    local sheet_dir="${COREDOTS}/.cheatsheets"
    local sheet="${1:-}"

    if [[ -z "${sheet}" ]]; then
        print -rl -- "${sheet_dir}"/*.md(:t:r)
        return 0
    fi

    local file="${sheet_dir}/${sheet}.md"
    if [[ ! -f "${file}" ]]; then
        echo "No cheatsheet for '${sheet}'. Available:" >&2
        print -rl -- "${sheet_dir}"/*.md(:t:r) >&2
        return 1
    fi

    glow "${file}"
}

_cheat() {
    local -a sheets
    sheets=("${COREDOTS}/.cheatsheets"/*.md(:t:r))
    _describe 'cheatsheet' sheets
}
compdef _cheat cheat

# ****
# Ghostty cursor trail
# ****
# Toggles the shader in the untracked config.local; off by default because
# the animation loop causes coil whine and battery drain on the laptop.
function ghostty-trail() {
    local local_cfg="${XDG_CONFIG_HOME:-${HOME}/.config}/ghostty/config.local"
    local -a trail_lines=(
        "custom-shader = shaders/cursor_trail.glsl"
        "custom-shader-animation = true"
    )

    case "${1:-status}" in
        on)
            ghostty-trail off >/dev/null
            print -rl -- "${trail_lines[@]}" >> "${local_cfg}"
            ;;
        off)
            [[ -f "${local_cfg}" ]] || { print "cursor trail: off"; return 0; }
            local line
            local -a kept=()
            while IFS= read -r line; do
                (( ${trail_lines[(Ie)${line}]} )) || kept+=("${line}")
            done < "${local_cfg}"
            if (( ${#kept} )); then
                print -rl -- "${kept[@]}" >| "${local_cfg}"
            else
                rm -f -- "${local_cfg}"
            fi
            ;;
        status) ;;
        *)
            print -u2 "usage: ghostty-trail [on|off|status]"
            return 1
            ;;
    esac

    if [[ "${1:-status}" != status ]]; then
        # SIGUSR2 makes every running Ghostty reload its config
        # match the command line: on NixOS the process name is ".ghostty-wrappe"
        pkill -USR2 -u "${USER}" -f '(^|/)ghostty( |$)' 2>/dev/null
    fi

    if [[ -f "${local_cfg}" ]] && grep -qxF "${trail_lines[1]}" "${local_cfg}"; then
        print "cursor trail: on"
    else
        print "cursor trail: off"
    fi
}

_ghostty-trail() { _values 'action' on off status; }
compdef _ghostty-trail ghostty-trail

# ****
# Autocomplete Red Dots
# ****
expand-or-complete-with-dots() {
    printf "${CMOCHA_PURPLE}......${NC}"
    zle expand-or-complete
    zle redisplay
}
zle -N expand-or-complete-with-dots

# Coding agents get guarded ssh, scp, kubectl, helm, flux, rsync and rm, which refuse deletes on servers
# (.agent-guard/guard); agent-ok lets one refused command through
function agent-ok() { "${HOME}/.dotfiles.core/.agent-guard/agent-ok" "$@"; }
function agy() { PATH="${HOME}/.dotfiles.core/.agent-guard/bin:${PATH}" command agy "$@"; }
function claude() { PATH="${HOME}/.dotfiles.core/.agent-guard/bin:${PATH}" command claude "$@"; }
