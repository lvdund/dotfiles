#!/bin/sh

# wget https://dl.google.com/go/go1.26.2.linux-amd64.tar.gz
# sudo tar -C /usr/local -zxvf go1.26.2.linux-amd64.tar.gz
# mkdir -p ~/env/gopath_main/{bin,pkg,src}

DOTFILES_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
CONFIG_DIR="$HOME/.config"
BASH_SOURCE_LINE='. "$HOME/.config/bash/bashrc.sh"'

usage() {
    echo "Usage: $0 clean|apply"
    echo "  clean  delete every config in ~/.config that this repo manages, and ble.sh"
    echo "  apply  link all repo configs into ~/.config with stow"
}

clean() {
    # One target per entry in the repo's config/ folder
    for src in "$DOTFILES_DIR"/config/*; do
        [ -e "$src" ] || continue
        target="$CONFIG_DIR/${src##*/}"
        # Never delete the repo itself (e.g. ~/.config links to config/)
        if [ ! -L "$target" ] && [ "$target" -ef "$src" ]; then
            echo "skip $target: it is the repo copy" >&2
            continue
        fi
        if [ -e "$target" ] || [ -L "$target" ]; then
            rm -rf -- "$target" && echo "removed $target"
        fi
    done

    # Drop the source line so bash does not look for the removed config
    if grep -qxF "$BASH_SOURCE_LINE" "$HOME/.bashrc" 2>/dev/null; then
        tmp=$(mktemp) || return 1
        grep -vxF "$BASH_SOURCE_LINE" "$HOME/.bashrc" >"$tmp"
        cat "$tmp" >"$HOME/.bashrc"
        rm -f "$tmp"
        echo "removed bash source line from $HOME/.bashrc"
    fi

    # Uninstall ble.sh and its cache and state; apply downloads it again
    for target in "$HOME/.local/share/blesh" "$HOME/.cache/blesh" "$HOME/.local/state/blesh"; do
        if [ -e "$target" ] || [ -L "$target" ]; then
            rm -rf -- "$target" && echo "removed $target"
        fi
    done
}

# ble.sh: fish-like highlighting, autosuggestions and Tab menu for bash
install_blesh() {
    [ -f "$HOME/.local/share/blesh/ble.sh" ] && return 0
    url=https://github.com/akinomyoga/ble.sh/releases/download/nightly/ble-nightly.tar.xz
    tmp=$(mktemp -d) || return 1
    curl -fsSL --proto '=https' -o "$tmp/ble.tar.xz" "$url" &&
        tar -xJf "$tmp/ble.tar.xz" -C "$tmp" &&
        bash "$tmp/ble-nightly/ble.sh" --install "$HOME/.local/share"
    status=$?
    rm -rf "$tmp"
    return "$status"
}

apply() {
    mkdir -p "$CONFIG_DIR" || exit 1

    stow --dir="$DOTFILES_DIR" --target="$CONFIG_DIR" --restow config || {
        echo "stow failed; run '$0 clean' first to remove conflicting configs" >&2
        exit 1
    }

    install_blesh || echo "ble.sh install failed; run '$0 apply' again to retry" >&2

    grep -qxF "$BASH_SOURCE_LINE" "$HOME/.bashrc" 2>/dev/null ||
        printf '\n%s\n' "$BASH_SOURCE_LINE" >>"$HOME/.bashrc"

    # Make bash the login shell
    case $(getent passwd "$(id -un)" | cut -d: -f7) in
        */bash) ;;
        *) chsh -s /bin/bash ;;
    esac
}

case "${1-}" in
    clean) clean ;;
    apply) apply ;;
    *)
        usage >&2
        exit 1
        ;;
esac
