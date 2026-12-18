# ****
# Load Plugin Manager (https://www.zapzsh.com/)
# ****
[ ! -f "${HOME}/.local/share/zap/zap.zsh" ] \
	&& zsh <(curl -s https://raw.githubusercontent.com/zap-zsh/zap/master/install.zsh) --branch release-v1 --keep
[ -f "${HOME}/.local/share/zap/zap.zsh" ] \
	&& source "$HOME/.local/share/zap/zap.zsh"

# Runs plugins right after the first prompt is drawn instead of before it
plug "romkatv/zsh-defer"

# Source a tool's `init zsh` output from a cache instead of forking the tool on
# every shell start. The cache key is the resolved binary path, its mtime and the
# args, so a Nix/package upgrade regenerates it.
zmodload -F zsh/stat b:zstat
function _cached_eval() {
    local name="$1"; shift
    local bin="${commands[$1]}"
    [[ -n "${bin}" ]] || return 0
    local cache="${XDG_CACHE_HOME:-${HOME}/.cache}/zsh/init-${name}.zsh"
    local -a mtime
    zstat -A mtime +mtime "${bin:A}" 2>/dev/null
    local key="${bin:A} ${mtime[1]} $*"
    if [[ ! -s "${cache}" || "$(<"${cache}.key" 2>/dev/null)" != "${key}" ]]; then
        mkdir -p "${cache:h}"
        "$@" >| "${cache}" 2>/dev/null && print -r -- "${key}" >| "${cache}.key"
    fi
    source "${cache}"
}

# ****
# Options Configuration (man zshoptions)
# ****
setopt autocd extendedglob nomatch menucomplete interactivecomments
setopt EXTENDED_HISTORY          # Write the history file in the ':start:elapsed;command' format.
setopt HIST_EXPIRE_DUPS_FIRST    # Expire a duplicate event first when trimming history.
setopt HIST_FIND_NO_DUPS         # Do not display a previously found event.
setopt HIST_IGNORE_ALL_DUPS      # Delete an old recorded event if a new event is a duplicate.
setopt HIST_IGNORE_DUPS          # Do not record an event that was just recorded again.
setopt HIST_IGNORE_SPACE         # Do not record an event starting with a space.
setopt HIST_SAVE_NO_DUPS         # Do not write a duplicate event to the history file.
setopt SHARE_HISTORY             # Share history between all sessions.
setopt HIST_VERIFY
unsetopt beep correct BANG_HIST
zle_highlight=('paste:none')

# ****
# Completion
# ****
plug "zsh-users/zsh-completions"
fpath=("${HOME}/.config/zsh/completions" "${HOME}/.local/share/zap/plugins/zsh-completions/src" $fpath)
autoload -Uz compinit
() {
    local dump="${ZDOTDIR:-$HOME}/.zcompdump"
    # full security scan at most once a day; -C trusts the dump otherwise
    if [[ ! -f "${dump}" || -n ${dump}(#qN.mh+24) ]]; then
        compinit -d "${dump}"
    else
        compinit -C -d "${dump}"
    fi
    [[ "${dump}.zwc" -nt "${dump}" ]] || { zcompile "${dump}" } &!
}
autoload -Uz +X bashcompinit && bashcompinit

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format $'\e[38;2;203;166;247m-- %d --\e[0m'
zstyle ':completion:*:warnings' format $'\e[38;2;243;139;168mno matches\e[0m'

# ****
# User Defined Locals
# ****
plug "${HOME}/.config/zsh/*"

# ****
# Plugins
# ****
plug "zap-zsh/exa"
# order matters: fzf-tab after compinit, syntax-highlighting last
zsh-defer plug "hlissner/zsh-autopair"
zsh-defer plug "zsh-users/zsh-history-substring-search"
zsh-defer plug "Aloxaf/fzf-tab"
zsh-defer plug "zsh-users/zsh-autosuggestions"
zsh-defer plug "zsh-users/zsh-syntax-highlighting"

if [[ -z "$SSH_CONNECTION" ]] && [[ "${TTY}" != "/dev/tty1" ]]; then
    _cached_eval omp oh-my-posh init zsh --strict --config "${HOME}/.config/ohmyposh/lean.yaml"
fi

# ****
# Trailing New Line
# Make a magenta block that is three spaces in length, instead of the %
# ****
PROMPT_EOL_MARK='%K{magenta} %k'

zle-line-init() {
    zle -K viins
    echo -ne '\e[6 q'  # beam cursor in insert mode
}

zle -N zle-line-init

zle-keymap-select() {
    [[ $KEYMAP == vicmd ]] && echo -ne '\e[2 q' || echo -ne '\e[6 q'
}

zle -N zle-keymap-select

# Strip trailing newline from pasted text
bracketed-paste() {
    zle .$WIDGET "$@"
    LBUFFER="${LBUFFER%$'\n'}"
}

zle -N bracketed-paste

# Start ssh-agent only when no agent socket is set (keyring, forwarding);
# checks the socket and PID directly instead of forking pgrep each shell
if [[ -n "${XDG_RUNTIME_DIR}" && ! -S "${SSH_AUTH_SOCK}" ]]; then
    () {
        local agent_env="${XDG_RUNTIME_DIR}/ssh-agent.env"
        [[ -f "${agent_env}" ]] && source "${agent_env}" >/dev/null
        if [[ ! -S "${SSH_AUTH_SOCK}" ]] || ! kill -0 "${SSH_AGENT_PID:-0}" 2>/dev/null; then
            ssh-agent >| "${agent_env}" && source "${agent_env}" >/dev/null
        fi
    }
fi

#**********
# Evaluations
#**********
_cached_eval direnv direnv hook zsh
_cached_eval atuin atuin init zsh
# --shims: tools resolve through mise's shim dir; skips the hook-env fork
# (~45 ms) that plain activate runs before every prompt
_cached_eval mise mise activate zsh --shims

[[ -f "${HOME}/.local/share/../bin/env" ]] && . "${HOME}/.local/share/../bin/env"
alias mo='DISPLAY=:0 nohup uv run ~/opt/mo.py > ~/opt/mo.log 2>&1 &'

# Machine-local config kept out of this repo (work helpers on the Macs)
[[ -f "${HOME}/.zshrc.local" ]] && source "${HOME}/.zshrc.local"
