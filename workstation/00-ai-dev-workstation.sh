#!/usr/bin/env bash
set -Eeuo pipefail

DRY_RUN=false
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --yes) ;;
        --help|-h)
            echo "Usage: sudo bash $0 [--dry-run] [--yes] [--help]"
            echo "Install AI/LLM developer tools, containers, pipx CLIs, and Node tooling."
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

log()   { printf '[%s] %s\n' "$(date '+%H:%M:%S')" "$*"; }
warn()  { printf '\033[1;33m[WARN]\033[0m %s\n' "$*"; }
info()  { printf '\033[0;36m[INFO]\033[0m %s\n' "$*"; }

REAL_USER="${SUDO_USER:-${USER:-$(whoami)}}"

run_as_user() {
    if [[ $EUID -eq 0 ]] && [[ -n "${SUDO_USER:-}" ]]; then
        dryrun runuser -l "$REAL_USER" -- "$@"
    else
        dryrun "$@"
    fi
}

log "=== AI Developer Workstation Setup (CachyOS / Arch) ==="

PKGS=(git curl wget base-devel ripgrep fd fzf bat eza jq yq neovim tmux zoxide atuin direnv starship podman podman-compose python python-pip python-pipx nodejs npm go rust cmake ninja gcc clang mold lazygit github-cli ollama)

declare -A _INSTALLED
while IFS= read -r p; do
    [[ -n "$p" ]] && _INSTALLED["$p"]=1
done < <(pacman -Qq "${PKGS[@]}" 2>/dev/null)

MISSING_PKGS=()
for pkg in "${PKGS[@]}"; do
    [[ -z "${_INSTALLED[$pkg]:-}" ]] && MISSING_PKGS+=("$pkg")
done

if [[ ${#MISSING_PKGS[@]} -gt 0 ]]; then
    dryrun sudo pacman -S --needed --noconfirm --overwrite '/usr/share/ollama/*' "${MISSING_PKGS[@]}"
else
    info "All AI developer pacman packages already installed."
fi

if ! pacman -Qq docker >/dev/null 2>&1 || [[ ${#MISSING_PKGS[@]} -gt 0 ]]; then
    dryrun sudo pacman -S --needed --noconfirm docker docker-compose || warn "Docker installation skipped (possibly due to podman-docker conflict)"
fi

if command -v docker >/dev/null 2>&1; then
    dryrun sudo systemctl enable --now docker || true
    dryrun sudo usermod -aG docker "$REAL_USER" || true
elif command -v podman >/dev/null 2>&1; then
    dryrun sudo systemctl enable --now podman.socket || true
fi

# Python AI CLI tools (installed into REAL_USER's ~/.local/bin, never /root)
run_as_user pipx ensurepath || true
run_as_user pipx install aider-chat || true
run_as_user pipx install llm || true

# Node global dev tools
dryrun npm install -g typescript eslint prettier || true

log "AI Developer Workstation setup complete."
