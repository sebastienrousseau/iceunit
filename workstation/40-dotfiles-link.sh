#!/usr/bin/env bash
set -Eeuo pipefail

DRY_RUN=false
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --yes) ;;
        --help|-h)
            echo "Usage: bash $0 [--dry-run] [--yes] [--help]"
            echo "Link user dotfiles from ~/.dotfiles into ~/.config."
            exit 0
            ;;
    esac
done

dryrun() {
    if $DRY_RUN; then
        printf '\033[1;30m[DRY-RUN]\033[0m %s\n' "$*"
    else
        "$@"
    fi
}

log() { printf '[%s] %s\n' "$(date '+%H:%M:%S')" "$*"; }

log "=== Linking Dotfiles ==="

# Resolve real user's home when invoked via sudo make install, else use $HOME
if [[ $EUID -eq 0 ]] && [[ -n "${SUDO_USER:-}" ]]; then
    REAL_USER="$SUDO_USER"
    REAL_HOME=$(getent passwd "$REAL_USER" 2>/dev/null | cut -d: -f6 || true)
    REAL_HOME="${REAL_HOME:-$HOME}"
else
    REAL_USER="${USER:-$(whoami)}"
    REAL_HOME="$HOME"
fi

DOTFILES_DIR="${REAL_HOME}/.dotfiles"
CONFIG_DIR="${REAL_HOME}/.config"

dryrun mkdir -p "$CONFIG_DIR"

link_file() {
    local src="$1"
    local dst="$2"
    if [[ -e "$dst" || -L "$dst" ]]; then
        log "Skipping existing $dst"
    else
        dryrun ln -s "$src" "$dst"
        if [[ $EUID -eq 0 ]] && [[ -n "${SUDO_USER:-}" ]] && ! $DRY_RUN; then
            chown -h "${REAL_USER}:${REAL_USER}" "$dst" 2>/dev/null || true
        fi
        log "Linked $dst"
    fi
}

[ -d "$DOTFILES_DIR/config/nvim" ] && link_file "$DOTFILES_DIR/config/nvim" "$CONFIG_DIR/nvim"
[ -d "$DOTFILES_DIR/config/ghostty" ] && link_file "$DOTFILES_DIR/config/ghostty" "$CONFIG_DIR/ghostty"
[ -d "$DOTFILES_DIR/config/niri" ] && link_file "$DOTFILES_DIR/config/niri" "$CONFIG_DIR/niri"
[ -f "$DOTFILES_DIR/config/starship.toml" ] && link_file "$DOTFILES_DIR/config/starship.toml" "$CONFIG_DIR/starship.toml"

log "Dotfiles linking complete."
