# Interactive bash setup.
# Sourced from the end of ~/.bashrc.

[[ $- == *i* ]] || return 0

# ble.sh: syntax highlighting, autosuggestions and completion menu.
# Load first without attaching; ble-attach runs at the end of this file.
if [[ -z ${BLE_VERSION-} && -f $HOME/.local/share/blesh/ble.sh ]]; then
    source "$HOME/.local/share/blesh/ble.sh" --attach=none --rcfile="$HOME/.config/bash/blerc.sh"
fi

# --- Environment ---
export RUSTUP_HOME="$HOME/.rustup"
export CARGO_HOME="$HOME/.cargo"
export GOPATH="$HOME/env/gopath_main"

__path_prepend() {
    [[ -d $1 && :$PATH: != *":$1:"* ]] && PATH="$1:$PATH"
}
for __dir in /usr/sbin /usr/local/go/bin /opt/nvim-linux-x86_64/bin \
    "$HOME/.npm-global/bin" "$GOPATH/bin" "$HOME/.local/bin" "$CARGO_HOME/bin"; do
    __path_prepend "$__dir"
done
unset __dir
unset -f __path_prepend
export PATH

HISTSIZE=100000
HISTFILESIZE=200000
HISTCONTROL=ignoreboth:erasedups

# Tab completion ignores upper/lower case (ble.sh reads this too).
bind 'set completion-ignore-case on'

# --- Aliases ---
alias v='nvim'
alias vi='nvim'
if command -v lsd >/dev/null; then
    alias ls='lsd'
    alias lsla='lsd -la'
else
    alias ls='ls --color=auto'
    alias lsla='ls -la --color=auto'
fi
alias grep='grep --color=auto'
alias gs='git status'
alias ga='git add'
alias gcm='git commit -m'
alias gph='git push'
alias gpl='git pull'
alias gco='git checkout'
alias cls="printf '\033[2J\033[3J\033[1;1H'"
alias ssh-kitty='kitty +kitten ssh'
alias ssh-vagrant-kitty='env TERM=xterm-256color vagrant ssh'
alias sudo-wayland='sudo -E WAYLAND_DISPLAY=$WAYLAND_DISPLAY XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR'

# --- Tools ---
if [[ -d $HOME/.local/share/fnm ]]; then
    PATH="$HOME/.local/share/fnm:$PATH"
    eval "$(fnm env --shell bash)"
fi

PATH="$HOME/env/lua-language-server-3.19.2-linux-x64/bin:$PATH"

if [[ -x $HOME/.local/bin/micromamba ]]; then
    export MAMBA_EXE="$HOME/.local/bin/micromamba"
    export MAMBA_ROOT_PREFIX="$HOME/micromamba"
    eval "$("$MAMBA_EXE" shell hook --shell bash --root-prefix "$MAMBA_ROOT_PREFIX")"
fi

# --- Prompt: user@host path (branch) > ---
__prompt_command() {
    # Path like fish's `prompt_pwd --full-length-dirs 3`
    local dir=$PWD
    [[ $dir == "$HOME" || $dir == "$HOME"/* ]] && dir="~${dir#"$HOME"}"
    local -a parts
    IFS=/ read -r -d '' -a parts < <(printf '%s\0' "$dir")
    local i n=${#parts[@]}
    for ((i = 0; i < n - 3; i++)); do
        if [[ ${parts[i]} == .* ]]; then
            parts[i]=${parts[i]:0:2}
        else
            parts[i]=${parts[i]:0:1}
        fi
    done
    local IFS=/
    __prompt_pwd=${parts[*]}
    [[ $PWD == / ]] && __prompt_pwd=/

    local branch
    branch=$(git branch --show-current 2>/dev/null)
    [[ -n $branch ]] || branch=$(git rev-parse --short HEAD 2>/dev/null)
    __prompt_git=${branch:+ ($branch)}

    __prompt_direnv=${DIRENV_DIR:+ ❄️}
}
[[ ${PROMPT_COMMAND[*]-} == *__prompt_command* ]] ||
    PROMPT_COMMAND="__prompt_command${PROMPT_COMMAND:+;$PROMPT_COMMAND}"

# Variables are expanded when the prompt is drawn, so directory and branch
# names are never evaluated as shell code.
PS1='\[\e]0;\u@\h: \w\a\]\[\e[36m\]\u@\h \[\e[34m\]${__prompt_pwd}\[\e[33m\]${__prompt_git}\[\e[35m\]${__prompt_direnv}\[\e[0m\] > '

[[ -z ${BLE_VERSION-} ]] || ble-attach
