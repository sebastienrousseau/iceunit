#!/usr/bin/env bash
# =============================================================================
# 05-desktop-base.sh
# Desktop Foundation for MacBook Air 2020 (MacBookAir9,1) on CachyOS
#
# Stack:
#   Compositor: Niri (scrollable-tiling Wayland compositor) + xwayland-satellite
#   Shell:      Dux Shell (dux-shell / dms) + Matugen Material 3 theming
#   Greeter:    greetd + greetd-tuigreet (fast TUI login -> niri-session)
#   Network:    NetworkManager with iwd Wi-Fi backend (T2 BCM4377b stability)
#   Audio:      PipeWire + WirePlumber
#   Hardware:   intel-ucode, fwupd, bluez, brightnessctl (video/input groups)
# =============================================================================

set -Eeuo pipefail

DRY_RUN=false
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --yes) ;;
        --help|-h)
            echo "Usage: sudo bash $0 [--dry-run] [--yes] [--help]"
            echo "Install and enable Niri, Dux Shell, greetd-tuigreet, and desktop services."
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

APPLIED=()
SKIPPED=()

mark_applied() { APPLIED+=("$1"); }
mark_skipped() { SKIPPED+=("$1"); }

require_root() {
    $DRY_RUN && return 0
    [[ $EUID -eq 0 ]] || error "Run with sudo: sudo bash $0"
}

# ── Pre-batch all missing desktop packages in a single pacman transaction ────
batch_install_all_desktop_pkgs() {
    local all_pkgs=(
        niri dux-shell xwayland-satellite xorg-xwayland greetd greetd-tuigreet
        xdg-desktop-portal xdg-desktop-portal-gnome xdg-desktop-portal-gtk
        gnome-keyring libsecret wl-clipboard cliphist wtype brightnessctl
        matugen cava qt6-multimedia-ffmpeg qt6ct networkmanager iwd
        pipewire pipewire-pulse wireplumber xdg-user-dirs
        noto-fonts noto-fonts-emoji ttf-dejavu ttf-liberation ttf-jetbrains-mono-nerd
        fwupd intel-ucode pacman-contrib bluez bluez-utils
    )
    if pacman -Qq "${all_pkgs[@]}" >/dev/null 2>&1; then
        return 0
    fi
    local missing=()
    for pkg in "${all_pkgs[@]}"; do
        pacman -Qq "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
    done
    if [[ ${#missing[@]} -gt 0 ]]; then
        header "Batch Provisioning Desktop Packages (${#missing[@]} missing)"
        dryrun pacman -S --needed --noconfirm "${missing[@]}"
    fi
}

# ── 1. Niri + Dux Shell + Wayland Stack ──────────────────────────────────────
install_desktop() {
    header "Desktop Environment (Niri + Dux Shell)"

    local de_pkgs=(
        niri
        dux-shell
        xwayland-satellite
        xorg-xwayland
        greetd
        greetd-tuigreet
        xdg-desktop-portal
        xdg-desktop-portal-gnome
        xdg-desktop-portal-gtk
        gnome-keyring
        libsecret
        wl-clipboard
        cliphist
        wtype
        brightnessctl
        matugen
        cava
        qt6-multimedia-ffmpeg
        qt6ct
    )
    if pacman -Qq "${de_pkgs[@]}" >/dev/null 2>&1; then
        success "Niri, Dux Shell, and Wayland components already installed"
        mark_skipped "desktop-environment"
        return
    fi

    local missing=()
    for pkg in "${de_pkgs[@]}"; do
        if ! pacman -Qq "$pkg" >/dev/null 2>&1; then
            missing+=("$pkg")
        fi
    done

    info "Installing Niri + Dux Shell stack: ${missing[*]}"
    dryrun pacman -S --needed --noconfirm "${missing[@]}"
    success "Niri and Dux Shell stack installed"
    mark_applied "desktop-environment"
}

# ── 2. NetworkManager + iwd Backend ──────────────────────────────────────────
setup_networkmanager() {
    header "NetworkManager (with iwd Wi-Fi backend)"

    local net_pkgs=(networkmanager iwd)
    local missing=()
    for pkg in "${net_pkgs[@]}"; do
        if ! pacman -Qq "$pkg" >/dev/null 2>&1; then
            missing+=("$pkg")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        info "Installing NetworkManager & iwd: ${missing[*]}"
        dryrun pacman -S --needed --noconfirm "${missing[@]}"
        mark_applied "networkmanager-install"
    else
        success "NetworkManager and iwd already installed"
    fi

    dryrun mkdir -p /etc/NetworkManager/conf.d
    if [[ ! -f /etc/NetworkManager/conf.d/wifi_backend.conf ]]; then
        dryrun tee /etc/NetworkManager/conf.d/wifi_backend.conf > /dev/null << 'EOF'
# Use iwd instead of wpa_supplicant for Apple T2 Broadcom BCM4377b stability
[device]
wifi.backend=iwd
EOF
        success "Configured NetworkManager to use iwd backend"
        mark_applied "networkmanager-iwd-backend"
    fi

    dryrun systemctl enable --now iwd 2>/dev/null || true

    if systemctl is-enabled NetworkManager >/dev/null 2>&1; then
        success "NetworkManager already enabled"
        mark_skipped "networkmanager-enable"
    else
        info "Enabling NetworkManager..."
        dryrun systemctl enable --now NetworkManager
        success "NetworkManager enabled"
        mark_applied "networkmanager-enable"
    fi
}

# ── 3. Audio Stack (PipeWire) ────────────────────────────────────────────────
setup_audio() {
    header "Audio Stack (PipeWire)"

    local audio_pkgs=(pipewire pipewire-pulse wireplumber)
    local missing=()

    for pkg in "${audio_pkgs[@]}"; do
        if ! pacman -Qq "$pkg" >/dev/null 2>&1; then
            missing+=("$pkg")
        fi
    done

    if [[ ${#missing[@]} -eq 0 ]]; then
        success "PipeWire audio stack already installed"
        mark_skipped "pipewire"
        return
    fi

    info "Installing PipeWire audio stack: ${missing[*]}"
    dryrun pacman -S --needed --noconfirm "${missing[@]}"
    success "PipeWire installed"
    mark_applied "pipewire"
}

# ── 4. XDG User Directories & Hardware Groups ────────────────────────────────
setup_xdg_dirs() {
    header "XDG User Directories & Backlight Groups"

    if ! pacman -Qq xdg-user-dirs >/dev/null 2>&1; then
        info "Installing xdg-user-dirs..."
        dryrun pacman -S --needed --noconfirm xdg-user-dirs
        mark_applied "xdg-user-dirs"
    else
        success "xdg-user-dirs already installed"
    fi

    if [[ -n "${SUDO_USER:-}" ]]; then
        info "Initialising XDG directories for ${SUDO_USER}..."
        dryrun sudo -u "$SUDO_USER" xdg-user-dirs-update
        if command -v usermod >/dev/null 2>&1; then
            info "Adding ${SUDO_USER} to video,input groups for brightnessctl..."
            dryrun usermod -aG video,input "$SUDO_USER" || true
        fi
        mark_applied "xdg-dirs-init"
    fi
}

# ── 5. Fonts ─────────────────────────────────────────────────────────────────
install_fonts() {
    header "Fonts"

    local font_pkgs=(
        noto-fonts
        noto-fonts-emoji
        ttf-dejavu
        ttf-liberation
        ttf-jetbrains-mono-nerd
    )
    local missing=()

    for pkg in "${font_pkgs[@]}"; do
        if ! pacman -Qq "$pkg" >/dev/null 2>&1; then
            missing+=("$pkg")
        fi
    done

    if [[ ${#missing[@]} -eq 0 ]]; then
        success "All font packages already installed"
        mark_skipped "fonts"
        return
    fi

    info "Installing fonts: ${missing[*]}"
    dryrun pacman -S --needed --noconfirm "${missing[@]}"
    success "Fonts installed"
    mark_applied "fonts"
}

# ── 6. Firmware Update Daemon ────────────────────────────────────────────────
setup_fwupd() {
    header "Firmware Updates (fwupd)"

    if ! pacman -Qq fwupd >/dev/null 2>&1; then
        info "Installing fwupd..."
        dryrun pacman -S --needed --noconfirm fwupd
        mark_applied "fwupd-install"
    else
        success "fwupd already installed"
    fi

    if systemctl is-enabled fwupd.service >/dev/null 2>&1; then
        success "fwupd.service already enabled"
        mark_skipped "fwupd-enable"
    else
        info "Enabling fwupd.service..."
        dryrun systemctl enable --now fwupd.service
        success "fwupd.service enabled"
        mark_applied "fwupd-enable"
    fi
}

# ── 7. CPU Microcode ─────────────────────────────────────────────────────────
install_microcode() {
    header "CPU Microcode"

    if pacman -Qq intel-ucode >/dev/null 2>&1; then
        success "intel-ucode already installed"
        mark_skipped "microcode"
        return
    fi

    info "Installing Intel CPU microcode..."
    dryrun pacman -S --needed --noconfirm intel-ucode
    success "intel-ucode installed"
    warn "Regenerate boot entries for microcode to take effect"
    mark_applied "microcode"
}

# ── 8. Maintenance Utilities ─────────────────────────────────────────────────
setup_maintenance_utils() {
    header "Maintenance Utilities"

    if ! pacman -Qq pacman-contrib >/dev/null 2>&1; then
        info "Installing pacman-contrib (paccache, checkupdates)..."
        dryrun pacman -S --needed --noconfirm pacman-contrib
        mark_applied "pacman-contrib"
    else
        success "pacman-contrib already installed"
    fi
}

# ── 9. System Timers ─────────────────────────────────────────────────────────
enable_timers() {
    header "System Timers"

    if systemctl is-enabled fstrim.timer >/dev/null 2>&1; then
        success "fstrim.timer already enabled"
        mark_skipped "fstrim-timer"
    else
        info "Enabling fstrim.timer for periodic SSD TRIM..."
        dryrun systemctl enable --now fstrim.timer
        success "fstrim.timer enabled"
        mark_applied "fstrim-timer"
    fi

    if systemctl is-enabled paccache.timer >/dev/null 2>&1; then
        success "paccache.timer already enabled"
        mark_skipped "paccache-timer"
    else
        if grep -q "^paccache.timer" < <(systemctl list-unit-files); then
            info "Enabling paccache.timer for weekly cache cleanup..."
            dryrun systemctl enable --now paccache.timer
            success "paccache.timer enabled"
            mark_applied "paccache-timer"
        else
            skip "paccache.timer unit not found (install pacman-contrib)"
            mark_skipped "paccache-timer"
        fi
    fi
}

# ── 10. Bluetooth Service ────────────────────────────────────────────────────
enable_bluetooth() {
    header "Bluetooth Service"

    if ! pacman -Qq bluez >/dev/null 2>&1 || ! pacman -Qq bluez-utils >/dev/null 2>&1; then
        info "Installing bluez and bluez-utils..."
        dryrun pacman -S --needed --noconfirm bluez bluez-utils
        mark_applied "bluetooth-install"
    else
        success "bluez already installed"
    fi

    if systemctl is-enabled bluetooth >/dev/null 2>&1; then
        success "bluetooth.service already enabled"
        mark_skipped "bluetooth-enable"
    else
        info "Enabling bluetooth.service..."
        dryrun systemctl enable --now bluetooth
        success "bluetooth.service enabled"
        mark_applied "bluetooth-enable"
    fi
}

# ── 11. Greetd + Tuigreet & Lid-Close Suspend ────────────────────────────────
setup_greetd() {
    header "Login Greeter (greetd + tuigreet)"

    if ! $DRY_RUN && ! pacman -Qq greetd >/dev/null 2>&1; then
        skip "greetd not installed — install desktop environment first"
        mark_skipped "greetd-enable"
        return
    fi

    # Disable conflicting display managers if previously enabled
    for dm in gdm sddm lightdm ly; do
        if systemctl is-enabled "${dm}.service" >/dev/null 2>&1; then
            info "Disabling conflicting display manager: ${dm}.service"
            dryrun systemctl disable "${dm}.service" || true
        fi
    done

    dryrun mkdir -p /etc/greetd
    if [[ -f /etc/greetd/config.toml ]] && ! $DRY_RUN; then
        cp /etc/greetd/config.toml /etc/greetd/config.toml.bak
    fi

    dryrun tee /etc/greetd/config.toml > /dev/null << 'EOF'
[terminal]
vt = 1

[default_session]
command = "tuigreet --time --asterisks --remember --remember-session --sessions /usr/share/wayland-sessions --cmd niri-session"
user = "greeter"
EOF
    success "greetd configured with tuigreet -> niri-session (/etc/greetd/config.toml)"

    # Ensure PAM unlocks gnome-keyring on greetd login
    if [[ -f /etc/pam.d/greetd ]] && ! grep -q "pam_gnome_keyring.so" /etc/pam.d/greetd 2>/dev/null; then
        info "Configuring /etc/pam.d/greetd for automatic gnome-keyring unlock..."
        if ! $DRY_RUN; then
            cp /etc/pam.d/greetd /etc/pam.d/greetd.bak
            cat > /etc/pam.d/greetd << 'EOF'
#%PAM-1.0
auth       required     pam_securetty.so
auth       requisite    pam_nologin.so
auth       include      system-local-login
auth       optional     pam_gnome_keyring.so
account    include      system-local-login
password   include      system-local-login
session    include      system-local-login
session    optional     pam_gnome_keyring.so auto_start
EOF
        else
            echo "[DRY-RUN] configure pam_gnome_keyring.so in /etc/pam.d/greetd"
        fi
    fi

    # Configure logind lid-close suspend (paired with Niri lid-close DMS lock)
    dryrun mkdir -p /etc/systemd/logind.conf.d
    dryrun tee /etc/systemd/logind.conf.d/10-macbook-lid.conf > /dev/null << 'EOF'
[Login]
HandleLidSwitch=suspend
HandleLidSwitchExternalPower=suspend
EOF

    if systemctl is-enabled greetd >/dev/null 2>&1; then
        success "greetd already enabled"
        mark_skipped "greetd-enable"
    else
        info "Enabling greetd..."
        dryrun systemctl enable greetd
        success "greetd enabled (will start on next reboot)"
        mark_applied "greetd-enable"
    fi
}

# ── Summary ──────────────────────────────────────────────────────────────────
print_summary() {
    header "Desktop Base Summary"

    if [[ ${#APPLIED[@]} -gt 0 ]]; then
        info "Applied:"
        for item in "${APPLIED[@]}"; do
            echo -e "  ${GREEN}+${RESET} $item"
        done
    fi

    if [[ ${#SKIPPED[@]} -gt 0 ]]; then
        info "Already configured:"
        for item in "${SKIPPED[@]}"; do
            echo -e "  ${CYAN}-${RESET} $item"
        done
    fi

    echo ""
    success "Desktop base setup complete"
}

# ── Main ─────────────────────────────────────────────────────────────────────
main() {
    for arg in "$@"; do
        case "$arg" in
            --dry-run|--yes|--help|-h) ;;
            *)
                echo "Usage: sudo bash $0 [--dry-run] [--yes] [--help]"
                exit 1
                ;;
        esac
    done
    require_root
    batch_install_all_desktop_pkgs
    install_desktop
    setup_networkmanager
    setup_audio
    setup_xdg_dirs
    install_fonts
    setup_fwupd
    install_microcode
    setup_maintenance_utils
    enable_timers
    enable_bluetooth
    setup_greetd
    print_summary
}

main "$@"
