#!/usr/bin/env bash
# =============================================================================
# 10-niri-setup.sh
# Niri + Dux Shell (dux-shell / dms) Configuration for MacBook Air 2020
#
# Hardware tuned for MacBookAir9,1:
#   • Display:  13.3-inch Retina eDP-1 (2560x1600 @ scale 1.6 -> 1600x1000)
#   • Trackpad: Apple Force Touch (tap, dwt, natural-scroll, clickfinger)
#   • Keyboard: Command (⌘) = Mod/Super; top row = media/brightness
#   • Shell:    Dux Shell (dms.service auto-started with niri.service)
#   • Backlight: Display via DMS IPC, keyboard via smc::kbd_backlight / apple::kbd_backlight
#   • Lid close: Locks session via DMS IPC before systemd-logind suspends
# =============================================================================

set -Eeuo pipefail

DRY_RUN=false
FORCE=false
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --yes) ;;
        --force) FORCE=true ;;
        --help|-h)
            echo "Usage: bash $0 [--dry-run] [--yes] [--force] [--help]"
            echo "Configure Niri and Dux Shell (dms) for MacBook Air 2020 (MacBookAir9,1)."
            exit 0
            ;;
    esac
done

dryrun() {
    if $DRY_RUN; then
        echo "[DRY-RUN] $*"
    else
        "$@"
    fi
}

RED='\033[0;31m'; YELLOW='\033[1;33m'; GREEN='\033[0;32m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

info()    { echo -e "${CYAN}[INFO]${RESET}  $*"; }
success() { echo -e "${GREEN}[OK]${RESET}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${RESET}  $*"; }
error()   { echo -e "${RED}[ERROR]${RESET} $*"; exit 1; }
header()  { echo -e "\n${BOLD}${CYAN}== $* ==${RESET}\n"; }
skip()    { echo -e "  ${YELLOW}-> skipped${RESET}  $*"; }

resolve_target_user() {
    REAL_USER="${SUDO_USER:-${USER:-$(whoami)}}"
    REAL_HOME=$(getent passwd "$REAL_USER" 2>/dev/null | cut -d: -f6 || true)
    REAL_HOME="${REAL_HOME:-$HOME}"
}

# ── 1. Directories & Retina Output Fragment ──────────────────────────────────
configure_niri_outputs() {
    header "Retina Display Output (eDP-1 2560x1600 @ 1.6x)"
    resolve_target_user

    local dms_dir="${REAL_HOME}/.config/niri/dms"
    local outputs_file="${dms_dir}/outputs.kdl"

    dryrun mkdir -p "$dms_dir" "${REAL_HOME}/Pictures/Screenshots"

    if [[ -s "$outputs_file" ]] && ! $FORCE; then
        skip "dms/outputs.kdl already exists (use --force to overwrite)"
        return
    fi

    if [[ -f "$outputs_file" ]] && ! $DRY_RUN; then
        cp "$outputs_file" "${outputs_file}.bak"
    fi

    dryrun tee "$outputs_file" > /dev/null << 'EOF'
// MacBook Air 2020 (MacBookAir9,1) — 13.3-inch Retina Display (2560x1600)
// Scale 1.6 yields a crisp 1600x1000 logical workspace for Niri columns.
output "eDP-1" {
    mode "2560x1600"
    scale 1.6
    position x=0 y=0
}
EOF
    success "Wrote Retina eDP-1 config to ${outputs_file}"
}

# ── 2. Primary Niri Configuration (config.kdl) ───────────────────────────────
configure_niri_config() {
    header "Niri Compositor Configuration (MacBookAir9,1 + Dux Shell)"
    resolve_target_user

    local niri_dir="${REAL_HOME}/.config/niri"
    local config_file="${niri_dir}/config.kdl"

    dryrun mkdir -p "$niri_dir"

    if [[ -f "$config_file" ]] && grep -q "Iceunit Niri Configuration" "$config_file" 2>/dev/null && ! $FORCE; then
        skip "config.kdl already managed by Iceunit (use --force to regenerate)"
        return
    fi

    if [[ -f "$config_file" ]] && ! $DRY_RUN; then
        cp "$config_file" "${config_file}.bak"
        info "Backed up existing config.kdl to ${config_file}.bak"
    fi

    dryrun tee "$config_file" > /dev/null << 'EOF'
// Iceunit Niri Configuration — MacBook Air 2020 (MacBookAir9,1) + Dux Shell
// Command (⌘) is Mod/Super. Top row defaults to media/brightness (hid_apple fnmode=1).

prefer-no-csd
screenshot-path "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png"

hotkey-overlay {
    skip-at-startup
}

input {
    keyboard {
        xkb {
            layout "us"
        }
        numlock
    }

    touchpad {
        tap
        dwt
        natural-scroll
        click-method "clickfinger"
        tap-button-map "left-right-middle"
        accel-profile "adaptive"
    }

    warp-mouse-to-focus
    focus-follows-mouse max-scroll-amount="0%"
}

// Dux Modular Shell (DMS) dynamic fragments (colors, Material 3 layout, outputs, rules)
include optional=true "dms/colors.kdl"
include optional=true "dms/layout.kdl"
include optional=true "dms/alttab.kdl"
include optional=true "dms/cursor.kdl"
include optional=true "dms/outputs.kdl"
include optional=true "dms/windowrules.kdl"
include optional=true "dms/binds.kdl"

// Lock via Dux Shell when MacBook Air lid closes (logind then suspends)
switch-events {
    lid-close {
        spawn "dms" "ipc" "call" "lock" "lock";
    }
}

// MacBook Air hardware & productivity bindings (override conflicting defaults)
binds {
    // Core launchers & Dux Shell modals
    Mod+Return { spawn "ghostty"; }
    Mod+Space { spawn "dms" "ipc" "call" "spotlight" "toggle"; }
    Mod+Comma { spawn "dms" "ipc" "call" "settings" "toggle"; }
    Mod+Shift+V { spawn "dms" "ipc" "call" "clipboard" "toggle"; }
    Mod+N { spawn "dms" "ipc" "call" "notifications" "toggle"; }
    Mod+Shift+C { spawn "dms" "ipc" "call" "control-center" "toggle"; }
    Mod+Shift+P { spawn "dms" "ipc" "call" "powermenu" "toggle"; }
    Mod+Ctrl+Q { spawn "dms" "ipc" "call" "lock" "lock"; }
    Mod+Alt+L { spawn "dms" "ipc" "call" "lock" "lock"; }
    Mod+E { spawn "nautilus"; }

    // Apple T2 audio & microphone keys (active even when locked)
    XF86AudioRaiseVolume allow-when-locked=true { spawn "dms" "ipc" "call" "audio" "increment" "5"; }
    XF86AudioLowerVolume allow-when-locked=true { spawn "dms" "ipc" "call" "audio" "decrement" "5"; }
    XF86AudioMute        allow-when-locked=true { spawn "dms" "ipc" "call" "audio" "mute"; }
    XF86AudioMicMute     allow-when-locked=true { spawn "dms" "ipc" "call" "mic" "mute"; }

    // Retina display backlight keys
    XF86MonBrightnessUp   allow-when-locked=true { spawn "dms" "ipc" "call" "brightness" "increment" "5"; }
    XF86MonBrightnessDown allow-when-locked=true { spawn "dms" "ipc" "call" "brightness" "decrement" "5"; }

    // Apple SMC keyboard backlight keys (supports both smc::kbd_backlight and apple::kbd_backlight)
    XF86KbdBrightnessUp allow-when-locked=true {
        spawn "sh" "-c" "for d in smc::kbd_backlight apple::kbd_backlight; do [ -d /sys/class/leds/$d ] && exec brightnessctl -d $d set +10%; done";
    }
    XF86KbdBrightnessDown allow-when-locked=true {
        spawn "sh" "-c" "for d in smc::kbd_backlight apple::kbd_backlight; do [ -d /sys/class/leds/$d ] && exec brightnessctl -d $d set 10%-; done";
    }

    // Screenshots (Print key + macOS Cmd+Shift+3/4/5 muscle memory)
    Print       { screenshot-screen; }
    Mod+Shift+3 { screenshot-screen; }
    Mod+Shift+4 { screenshot; }
    Mod+Shift+5 { screenshot-window; }
    Mod+Shift+S { screenshot; }

    // Window & scrollable-column navigation
    Mod+Q { close-window; }
    Mod+O { toggle-overview; }

    Mod+Left  { focus-column-left; }
    Mod+Right { focus-column-right; }
    Mod+Down  { focus-window-or-workspace-down; }
    Mod+Up    { focus-window-or-workspace-up; }
    Mod+H     { focus-column-left; }
    Mod+L     { focus-column-right; }
    Mod+J     { focus-window-or-workspace-down; }
    Mod+K     { focus-window-or-workspace-up; }

    Mod+Shift+Left  { move-column-left; }
    Mod+Shift+Right { move-column-right; }
    Mod+Shift+Down  { move-window-down-or-to-workspace-down; }
    Mod+Shift+Up    { move-window-up-or-to-workspace-up; }
    Mod+Shift+H     { move-column-left; }
    Mod+Shift+L     { move-column-right; }
    Mod+Shift+J     { move-window-down-or-to-workspace-down; }
    Mod+Shift+K     { move-window-up-or-to-workspace-up; }

    // Workspaces 1-9
    Mod+1 { focus-workspace 1; }
    Mod+2 { focus-workspace 2; }
    Mod+3 { focus-workspace 3; }
    Mod+4 { focus-workspace 4; }
    Mod+5 { focus-workspace 5; }
    Mod+6 { focus-workspace 6; }
    Mod+7 { focus-workspace 7; }
    Mod+8 { focus-workspace 8; }
    Mod+9 { focus-workspace 9; }

    Mod+Ctrl+1 { move-column-to-workspace 1; }
    Mod+Ctrl+2 { move-column-to-workspace 2; }
    Mod+Ctrl+3 { move-column-to-workspace 3; }
    Mod+Ctrl+4 { move-column-to-workspace 4; }
    Mod+Ctrl+5 { move-column-to-workspace 5; }
    Mod+Ctrl+6 { move-column-to-workspace 6; }
    Mod+Ctrl+7 { move-column-to-workspace 7; }
    Mod+Ctrl+8 { move-column-to-workspace 8; }
    Mod+Ctrl+9 { move-column-to-workspace 9; }

    // Column width & stacking controls
    Mod+R            { switch-preset-column-width; }
    Mod+F            { maximize-column; }
    Mod+Shift+F      { fullscreen-window; }
    Mod+C            { center-column; }
    Mod+Minus        { set-column-width "-10%"; }
    Mod+Equal        { set-column-width "+10%"; }
    Mod+BracketLeft  { consume-or-expel-window-left; }
    Mod+BracketRight { consume-or-expel-window-right; }

    Mod+Shift+E { quit; }
}
EOF
    success "Wrote Niri configuration to ${config_file}"
}

# ── 3. Dux Shell (dms.service) Systemd Integration & Setup ───────────────────
setup_dms_service() {
    header "Dux Shell (dms.service) Autostart & Fragments"
    resolve_target_user

    local wants_dir="${REAL_HOME}/.config/systemd/user/niri.service.wants"
    local link_path="${wants_dir}/dms.service"

    dryrun mkdir -p "$wants_dir"

    if [[ -L "$link_path" ]]; then
        skip "dms.service already linked to niri.service.wants"
    else
        dryrun ln -sf /usr/lib/systemd/user/dms.service "$link_path"
        success "Linked dms.service into niri.service.wants"
    fi

    if command -v dms >/dev/null 2>&1; then
        info "Generating default Dux Shell KDL fragments (dms setup)..."
        if [[ $EUID -eq 0 ]] && [[ -n "${SUDO_USER:-}" ]]; then
            dryrun runuser -l "$REAL_USER" -- dms setup || warn "dms setup returned non-zero (will complete on first login)"
        else
            dryrun dms setup || warn "dms setup returned non-zero (will complete on first login)"
        fi
        success "Dux Shell fragments initialised"
    else
        info "dms binary not found yet — install dux-shell via 05-desktop-base.sh first"
    fi
}

# ── 4. Wayland HiDPI Environment & Ghostty Retina Defaults ───────────────────
configure_wayland_Polish() {
    header "Wayland HiDPI Environment & Ghostty Retina Config"
    resolve_target_user

    local env_dir="${REAL_HOME}/.config/environment.d"
    local env_file="${env_dir}/10-iceunit-wayland.conf"
    dryrun mkdir -p "$env_dir"

    if [[ ! -f "$env_file" ]] || $FORCE; then
        dryrun tee "$env_file" > /dev/null << 'EOF'
# Iceunit Wayland HiDPI & Theme Environment (Niri + Dux Shell)
ELECTRON_OZONE_PLATFORM_HINT=auto
MOZ_ENABLE_WAYLAND=1
QT_QPA_PLATFORM=wayland;xcb
QT_QPA_PLATFORMTHEME=qt6ct
QT_WAYLAND_DISABLE_WINDOWDECORATION=1
XDG_CURRENT_DESKTOP=niri
XDG_SESSION_TYPE=wayland
EOF
        success "Wrote Wayland HiDPI environment (${env_file})"
    else
        skip "Wayland environment drop-in already exists"
    fi

    local ghostty_dir="${REAL_HOME}/.config/ghostty"
    local ghostty_conf="${ghostty_dir}/config"
    if [[ ! -f "$ghostty_conf" ]] || $FORCE; then
        dryrun mkdir -p "$ghostty_dir"
        dryrun tee "$ghostty_conf" > /dev/null << 'EOF'
# Iceunit Ghostty Configuration — MacBook Air 2020 Retina (Niri + Dux Shell)
font-family = JetBrainsMono Nerd Font
font-size = 13
window-decoration = false
window-padding-x = 10
window-padding-y = 8
copy-on-select = clipboard
confirm-close-surface = false
EOF
        success "Wrote Retina Ghostty defaults (${ghostty_conf})"
    else
        skip "Ghostty config already exists — preserving user customisations"
    fi
}

# ── 5. Ownership & KDL Validation ────────────────────────────────────────────
validate_setup() {
    header "Permissions & Validation"
    resolve_target_user

    if [[ $EUID -eq 0 ]] && [[ -n "${SUDO_USER:-}" ]] && ! $DRY_RUN; then
        chown -R "${REAL_USER}:${REAL_USER}" \
            "${REAL_HOME}/.config/niri" \
            "${REAL_HOME}/.config/systemd" \
            "${REAL_HOME}/.config/environment.d" \
            "${REAL_HOME}/.config/ghostty" \
            "${REAL_HOME}/Pictures" 2>/dev/null || true
        success "Ownership set to ${REAL_USER}"
    fi

    local config_file="${REAL_HOME}/.config/niri/config.kdl"
    if ! $DRY_RUN && command -v niri >/dev/null 2>&1 && [[ -f "$config_file" ]]; then
        info "Validating Niri configuration syntax..."
        if niri validate -c "$config_file"; then
            success "Niri configuration passed validation"
        else
            error "Niri configuration failed validation: ${config_file}"
        fi
    fi

    success "Niri + Dux Shell workstation configuration complete"
}

main() {
    for arg in "$@"; do
        case "$arg" in
            --dry-run|--yes|--force|--help|-h) ;;
            *)
                echo "Usage: bash $0 [--dry-run] [--yes] [--force] [--help]"
                exit 1
                ;;
        esac
    done
    configure_niri_outputs
    configure_niri_config
    setup_dms_service
    configure_wayland_Polish
    validate_setup
}

main "$@"
