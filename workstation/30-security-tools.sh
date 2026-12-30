#!/usr/bin/env bash
set -Eeuo pipefail

DRY_RUN=false
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --yes) ;;
        --help|-h)
            echo "Usage: sudo bash $0 [--dry-run] [--yes] [--help]"
            echo "Install security tools (gitleaks, age, sops) and enable UFW firewall."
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

log "=== Security Tooling Setup ==="

PKGS=(gitleaks age sops openssh gnupg ufw)
declare -A _INSTALLED
while IFS= read -r p; do
    [[ -n "$p" ]] && _INSTALLED["$p"]=1
done < <(pacman -Qq "${PKGS[@]}" 2>/dev/null)

MISSING_PKGS=()
for pkg in "${PKGS[@]}"; do
    [[ -z "${_INSTALLED[$pkg]:-}" ]] && MISSING_PKGS+=("$pkg")
done

if [[ ${#MISSING_PKGS[@]} -gt 0 ]]; then
    dryrun sudo pacman -S --needed --noconfirm "${MISSING_PKGS[@]}"
else
    log "All security packages already installed."
fi

dryrun sudo systemctl enable --now ufw || true
dryrun sudo ufw default deny incoming || true
dryrun sudo ufw default allow outgoing || true

log "Security tooling configured."
