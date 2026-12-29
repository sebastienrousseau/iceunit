#!/usr/bin/env bash
set -Eeuo pipefail

DRY_RUN=false
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --yes) ;;
        --help|-h)
            echo "Usage: sudo bash $0 [--dry-run] [--yes] [--help]"
            echo "Install Kubernetes, Terraform, Ansible, and cloud-native tooling."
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

log "=== DevOps Tooling Setup ==="

PKGS=(kubectl helm k9s terraform ansible stern dive rsync)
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
    log "All DevOps packages already installed."
fi

if command -v kubectl >/dev/null 2>&1 && [[ -d /etc/bash_completion.d ]]; then
    dryrun kubectl completion bash | sudo tee /etc/bash_completion.d/kubectl >/dev/null || true
fi

log "DevOps tooling installed."
