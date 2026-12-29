#!/usr/bin/env bash
# =============================================================================
# install.sh
# Zero-prerequisite unified entry point for the Iceunit (ICU) TUI installer.
#
# Features:
#   • Auto-elevates via sudo when needed (preserving SUDO_USER & profile env)
#   • Auto-installs Go & Make via pacman on fresh minimal CachyOS TTY installs
#   • Compiles installer_bin once (rebuilding only when Go sources change)
#   • Supports --minimal (core T2 + Niri + Dux Shell + greetd only) & --dry-run
#   • Automatically runs 99-verify-install.sh health audit upon completion
# =============================================================================

set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=false
PROFILE="${ICEUNIT_PROFILE:-full}"
FORWARD_ARGS=()

usage() {
    cat << 'EOF'
Usage: bash install.sh [--minimal] [--dry-run] [--help]

Install and configure Iceunit (CachyOS + Niri + Dux Shell) on MacBook Air 2020 (T2).

Options:
  --minimal    Install core T2 hardware fixes, Niri, Dux Shell, and greetd only
               (skips optional AI, DevOps, browser/office apps, and vault)
  --dry-run    Preview all module actions without modifying the system
  --help, -h   Show this help message
EOF
}

for arg in "$@"; do
    case "$arg" in
        --help|-h)
            usage
            exit 0
            ;;
        --dry-run)
            DRY_RUN=true
            FORWARD_ARGS+=("--dry-run")
            ;;
        --minimal)
            PROFILE="minimal"
            ;;
        *)
            FORWARD_ARGS+=("$arg")
            ;;
    esac
done

export ICEUNIT_PROFILE="$PROFILE"

# Auto-elevate to root for real installations so child modules never fail mid-run
if ! $DRY_RUN && [[ $EUID -ne 0 ]]; then
    printf '\033[0;36m[INFO]\033[0m Elevating privileges via sudo for system configuration...\n'
    exec sudo --preserve-env=SKIP_T2_CHECK,ICEUNIT_PROFILE bash "$0" "$@"
fi

# Auto-bootstrap Go and Make on a fresh minimal CachyOS TTY installation
MISSING_PREREQS=()
command -v go >/dev/null 2>&1 || MISSING_PREREQS+=(go)
command -v make >/dev/null 2>&1 || MISSING_PREREQS+=(make)

if [[ ${#MISSING_PREREQS[@]} -gt 0 ]]; then
    if $DRY_RUN; then
        printf '\033[1;30m[DRY-RUN]\033[0m pacman -S --needed --noconfirm %s\n' "${MISSING_PREREQS[*]}"
    elif command -v pacman >/dev/null 2>&1; then
        printf '\033[0;36m[INFO]\033[0m Bootstrapping installer prerequisites (%s)...\n' "${MISSING_PREREQS[*]}"
        pacman -Sy --needed --noconfirm "${MISSING_PREREQS[@]}"
    else
        printf '\033[0;31m[ERROR]\033[0m Missing required tools (%s) and pacman is unavailable.\n' "${MISSING_PREREQS[*]}" >&2
        exit 1
    fi
fi

if ! command -v go >/dev/null 2>&1; then
    printf '\033[0;31m[ERROR]\033[0m Go toolchain is required to run the TUI installer.\n' >&2
    exit 1
fi

printf '\033[1;36mRunning the Iceunit (ICU) installer (profile: %s)...\033[0m\n' "$ICEUNIT_PROFILE"

INSTALLER_DIR="${ROOT_DIR}/installer"
INSTALLER_BIN="${INSTALLER_DIR}/installer_bin"

# Build cached binary when missing or older than Go sources / go.mod
if [[ ! -x "$INSTALLER_BIN" ]] \
    || [[ "${INSTALLER_DIR}/main.go" -nt "$INSTALLER_BIN" ]] \
    || [[ "${INSTALLER_DIR}/cli.go" -nt "$INSTALLER_BIN" ]] \
    || [[ "${INSTALLER_DIR}/go.mod" -nt "$INSTALLER_BIN" ]]; then
    (cd "$INSTALLER_DIR" && go build -o "$INSTALLER_BIN" .)
fi

"$INSTALLER_BIN" --yes "${FORWARD_ARGS[@]}"

if ! $DRY_RUN; then
    printf '\n\033[1;36mRunning post-install system health audit...\033[0m\n'
    bash "${ROOT_DIR}/scripts/99-verify-install.sh"
    printf '\033[1;32m[OK]\033[0m Iceunit installation finished. Reboot into greetd -> Niri + Dux Shell with: sudo reboot\n'
fi
