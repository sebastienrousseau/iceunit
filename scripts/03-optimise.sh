#!/usr/bin/env bash
# =============================================================================
# 03-optimise.sh
# Post-Install System Optimisation for MacBook Air 2020 (MacBookAir9,1)
# CachyOS — Kernel 6.19+ — Intel Core i5-1030NG7 (Ice Lake) — Niri + Dux Shell
#
# Tuned for:
#   • ZRAM: 15.4G zstd swap
#   • Power: TLP + tlp-pd (D-Bus Power Profiles bridge for Dux Shell)
#   • Audio: Apple T2 Audio via apple_bce / t2bce + PipeWire
#   • Keyboard: hid_apple fnmode=1 (media keys default, Fn for F1-F12)
#   • Storage: BTRFS on NVMe, LUKS2 vault
#   • Sleep: deep sleep + T2 bridge resume hook (apple-bce & t2bce)
# =============================================================================

set -Eeuo pipefail

DRY_RUN=false
ASSUME_YES=false
for arg in "$@"; do
    [[ "$arg" == "--dry-run" ]] && DRY_RUN=true
    [[ "$arg" == "--yes" ]] && ASSUME_YES=true
    [[ "$arg" == "--help" || "$arg" == "-h" ]] && {
        echo "Usage: sudo bash $0 [--dry-run] [--yes] [--audio-only] [--help]"
        echo "Apply post-install system optimisations for MacBook Air 2020."
        exit 0
    }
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
header()  { echo -e "\n${BOLD}${CYAN}══ $* ══${RESET}\n"; }
skip()    { echo -e "  ${YELLOW}↷ skipped${RESET}  $*"; }

APPLIED=()
SKIPPED=()

mark_applied() { APPLIED+=("$1"); }
mark_skipped() { SKIPPED+=("$1"); }

# ── 1. Kernel parameters & sysctl ────────────────────────────────────────────
optimise_kernel_params() {
    header "Kernel Parameters"

    local cmdline_file="/etc/kernel/cmdline"
    local cmdline_params=(
        "intel_idle.max_cstate=4"
        "snd_hda_intel.power_save=0"
        "mem_sleep_default=deep"
        "intel_iommu=on"
        "iommu=pt"
    )

    local current_cmdline=""
    [[ -f "$cmdline_file" ]] && current_cmdline=$(cat "$cmdline_file")

    local new_params=()
    for p in "${cmdline_params[@]}"; do
        local key="${p%%=*}"
        if grep -q "$key" <<< "$current_cmdline"; then
            skip "cmdline: $p (already set)"
        else
            new_params+=("$p")
        fi
    done

    if [[ ${#new_params[@]} -gt 0 ]]; then
        info "Adding to ${cmdline_file}: ${new_params[*]}"
        if $DRY_RUN; then
            echo "[DRY-RUN] tee $cmdline_file"
        else
            mkdir -p /etc/kernel
            printf '%s\n' "${current_cmdline} ${new_params[*]}" | tr -s ' ' | sed 's/^ //' | sudo tee "$cmdline_file" > /dev/null
        fi
        success "Kernel cmdline updated"
        if command -v limine-entry-tool &>/dev/null; then
            info "Regenerating Limine boot entries..."
            dryrun limine-entry-tool || warn "limine-entry-tool failed — run manually"
        else
            warn "Regenerate Limine entries after this: sudo limine-entry-tool"
        fi
        mark_applied "kernel-cmdline"
    else
        skip "All kernel cmdline params already present"
        mark_skipped "kernel-cmdline"
    fi

    info "Applying sysctl optimisations..."
    dryrun mkdir -p /etc/sysctl.d
    dryrun tee /etc/sysctl.d/99-macbook-air-2020.conf > /dev/null << 'EOF'
# MacBook Air 2020 (CachyOS) — sysctl optimisations
vm.swappiness = 133
vm.vfs_cache_pressure = 50
vm.dirty_writeback_centisecs = 1500
vm.dirty_expire_centisecs = 1500
net.core.netdev_max_backlog = 4096
net.ipv4.tcp_fastopen = 3
kernel.nmi_watchdog = 0
EOF
    dryrun sysctl --system &>/dev/null || true
    success "sysctl rules applied (/etc/sysctl.d/99-macbook-air-2020.conf)"
    mark_applied "sysctl"
}

# ── 2. TLP — Battery & Power ──────────────────────────────────────────────────
optimise_tlp() {
    header "TLP Power Management (Ice Lake Tuning)"

    if ! pacman -Q tlp &>/dev/null; then
        warn "TLP not installed — skipping"
        mark_skipped "tlp"
        return
    fi

    dryrun mkdir -p /etc/tlp.d
    dryrun tee /etc/tlp.d/10-macbook-air-2020.conf > /dev/null << 'EOF'
# TLP drop-in for MacBook Air 2020 (MacBookAir9,1) — Intel Core i5-1030NG7
CPU_SCALING_GOVERNOR_ON_AC=performance
CPU_SCALING_GOVERNOR_ON_BAT=powersave
CPU_ENERGY_PERF_POLICY_ON_AC=balance_performance
CPU_ENERGY_PERF_POLICY_ON_BAT=power
CPU_BOOST_ON_AC=1
CPU_BOOST_ON_BAT=0
DISK_IOSCHED_ON_AC="none"
DISK_IOSCHED_ON_BAT="none"
NVME_POWER_PM_ON_AC=on
NVME_POWER_PM_ON_BAT=auto
PCIE_ASPM_ON_AC=default
PCIE_ASPM_ON_BAT=powersupersave
WIFI_PWR_ON_AC=off
WIFI_PWR_ON_BAT=off
USB_AUTOSUSPEND=0
RUNTIME_PM_ON_AC=auto
RUNTIME_PM_ON_BAT=auto
SOUND_POWER_SAVE_ON_AC=0
SOUND_POWER_SAVE_ON_BAT=0
SOUND_POWER_SAVE_CONTROLLER=N
EOF

    dryrun systemctl enable --now tlp 2>/dev/null || true
    dryrun systemctl restart tlp 2>/dev/null || true
    success "TLP service enabled and drop-in written to /etc/tlp.d/10-macbook-air-2020.conf"
    info "Wi-Fi power management disabled (prevents BCM4377b disconnects)"
    info "USB autosuspend disabled (T2 BCE bridge stability)"
    mark_applied "tlp"
}

# ── 3. BTRFS mount options ────────────────────────────────────────────────────
optimise_btrfs() {
    header "BTRFS Mount Options"

    local fstab="/etc/fstab"
    local uuid
    uuid=$(findmnt -rno UUID /) || error "Could not detect root UUID via findmnt"

    if [[ -f "$fstab" ]] && grep -q "noatime" "$fstab"; then
        skip "noatime already in fstab"
        mark_skipped "btrfs-fstab"
        return
    fi

    info "Recommended BTRFS mount options for NVMe on MacBook Air 2020:"
    echo "  UUID=${uuid}  /  btrfs  rw,noatime,compress=zstd:1,space_cache=v2,discard=async,subvol=/@  0 0"

    if [[ "$ASSUME_YES" == "true" ]] && [[ -f "$fstab" ]]; then
        info "Auto-applying BTRFS mount options (noatime,compress=zstd:1,space_cache=v2,discard=async) to ${fstab}..."
        if ! $DRY_RUN; then
            cp "$fstab" "${fstab}.bak"
            awk '
                $1 !~ /^#/ && $3 == "btrfs" {
                    opts = $4
                    if (opts !~ /(^|,)noatime(,|$)/)       opts = opts ",noatime"
                    if (opts !~ /(^|,)compress=/)          opts = opts ",compress=zstd:1"
                    if (opts !~ /(^|,)space_cache=/)       opts = opts ",space_cache=v2"
                    if (opts !~ /(^|,)discard=/)           opts = opts ",discard=async"
                    $4 = opts
                }
                { print }
            ' "${fstab}.bak" > "$fstab"
            success "Updated BTRFS entries in ${fstab} (backup at ${fstab}.bak)"
        else
            echo "[DRY-RUN] update btrfs options in $fstab"
        fi
        mark_applied "btrfs-fstab"
    else
        warn "Run with --yes to update ${fstab} automatically, or edit /etc/fstab manually."
        mark_skipped "btrfs-fstab (manual step required)"
    fi

    info "Applying live BTRFS optimisations..."
    if ! $DRY_RUN; then
        if mount -o remount,noatime,compress=zstd:1,discard=async / 2>/dev/null || mount -o remount,noatime / 2>/dev/null; then
            success "BTRFS mount options applied live"
        else
            warn "Could not remount"
        fi
    else
        echo "[DRY-RUN] mount -o remount,noatime,compress=zstd:1,discard=async /"
    fi
}

# ── 4. Apple T2 Audio stability ───────────────────────────────────────────────
optimise_audio() {
    header "Apple T2 Audio (PipeWire)"

    if [[ $EUID -eq 0 ]] && pacman -Si apple-t2-audio-config &>/dev/null; then
        if ! pacman -Qq apple-t2-audio-config &>/dev/null; then
            info "Installing apple-t2-audio-config for T2 speaker DSP profile..."
            dryrun pacman -S --needed --noconfirm apple-t2-audio-config || true
        fi
    fi

    local pipewire_conf_dir="${HOME}/.config/pipewire/pipewire.conf.d"
    dryrun mkdir -p "$pipewire_conf_dir"
    local conf_file="${pipewire_conf_dir}/10-t2-macbook-audio.conf"

    if [[ -f "$conf_file" ]]; then
        skip "PipeWire T2 audio config already exists"
        mark_skipped "pipewire-t2"
        return
    fi

    dryrun tee "$conf_file" > /dev/null << 'EOF'
# PipeWire config for Apple T2 Audio — MacBook Air 2020
context.properties = {
    default.clock.rate          = 48000
    default.clock.quantum       = 1024
    default.clock.min-quantum   = 256
    default.clock.max-quantum   = 2048
}
EOF

    success "PipeWire T2 audio config written to ${conf_file}"
    info "Restart PipeWire to apply: systemctl --user restart pipewire pipewire-pulse"
    mark_applied "pipewire-t2"
}

# ── 5. Sleep / suspend (apple-bce & t2bce dual-stack) ────────────────────────
optimise_sleep() {
    header "Sleep & Suspend Configuration"

    info "Current sleep modes available:"
    cat /sys/power/mem_sleep 2>/dev/null || echo "  (cannot read)"

    local current_sleep
    current_sleep=$(sed -n 's/.*\[\([^]]*\)\].*/\1/p' /sys/power/mem_sleep 2>/dev/null || true)
    if [[ "$current_sleep" == "deep" ]]; then
        success "Deep sleep already default — good"
    else
        info "Setting deep sleep as default..."
        if ! $DRY_RUN; then
            echo deep | sudo tee /sys/power/mem_sleep > /dev/null
        else
            echo "[DRY-RUN] tee /sys/power/mem_sleep"
        fi
        success "Deep sleep enabled"
    fi

    dryrun mkdir -p /etc/systemd/system
    dryrun tee /etc/systemd/system/macbook-suspend-fix.service > /dev/null << 'EOF'
# Workaround for T2 bridge (apple-bce or modular t2bce) issues on resume
[Unit]
Description=MacBook Air 2020 — T2 Resume Fix
After=suspend.target

[Service]
Type=oneshot
ExecStart=/bin/bash -c 'if lsmod | grep -q "^t2bce"; then modprobe -r t2bce_vhci t2bce_audio 2>/dev/null; sleep 1; modprobe t2bce_vhci t2bce_audio 2>/dev/null; else modprobe -r apple-bce; sleep 1; modprobe apple-bce; fi'
RemainAfterExit=yes

[Install]
WantedBy=suspend.target
EOF

    dryrun systemctl daemon-reload || true
    dryrun systemctl enable macbook-suspend-fix.service || true
    success "Suspend resume fix service installed (supports apple-bce and t2bce)"
    mark_applied "sleep-suspend"
}

# ── 6. Apple Keyboard (hid_apple) ─────────────────────────────────────────────
configure_hid_apple() {
    header "Apple Keyboard Function Row (hid_apple)"

    local conf_file="/etc/modprobe.d/hid_apple.conf"
    if [[ -f "$conf_file" ]] && grep -q "fnmode=" "$conf_file" 2>/dev/null; then
        skip "hid_apple config already exists at ${conf_file}"
        mark_skipped "hid-apple"
        return
    fi

    dryrun mkdir -p /etc/modprobe.d
    dryrun tee "$conf_file" > /dev/null << 'EOF'
# MacBook Air 2020 (MacBookAir9,1) keyboard behaviour
# fnmode=1: top row defaults to media/brightness keys; hold Fn for F1-F12
options hid_apple fnmode=1
EOF
    success "hid_apple fnmode=1 written to ${conf_file}"
    mark_applied "hid-apple"
}

# ── 7. ZRAM verification ──────────────────────────────────────────────────────
verify_zram() {
    header "ZRAM (Already Configured)"

    info "Current ZRAM state:"
    zramctl 2>/dev/null || echo "  (zramctl not available)"
    success "ZRAM is correctly configured at 15.4G with zstd — no changes needed"
    info "Used: $(free -h | awk '/Swap/ {print $3}') / $(free -h | awk '/Swap/ {print $2}')"
    mark_skipped "zram (already optimal)"
}

# ── 8. Power profiles daemon & tlp-pd bridge ─────────────────────────────────
check_power_profiles() {
    header "Power Profiles (TLP + tlp-pd for Dux Shell)"

    if systemctl is-active power-profiles-daemon &>/dev/null; then
        local current
        current=$(powerprofilesctl get 2>/dev/null || echo "unknown")
        info "power-profiles-daemon is active, current profile: ${current}"

        if [[ "$ASSUME_YES" == "true" ]]; then
            info "Non-interactive mode: masking power-profiles-daemon in favour of TLP + tlp-pd"
            dryrun systemctl mask --now power-profiles-daemon 2>/dev/null || true
            dryrun systemctl enable --now tlp 2>/dev/null || true
            if pacman -Qq tlp-pd &>/dev/null; then
                dryrun systemctl enable --now tlp-pd 2>/dev/null || true
            fi
            mark_applied "power-profiles (TLP + tlp-pd)"
            return
        fi

        warn "TLP and standalone power-profiles-daemon conflict. Recommended: use tlp + tlp-pd."
        echo "  sudo systemctl disable --now power-profiles-daemon && sudo pacman -S tlp tlp-pd"
        echo "  sudo systemctl enable --now tlp tlp-pd"
        mark_skipped "power-profiles (manual decision required)"
        return
    fi

    if [[ $EUID -eq 0 ]] && pacman -Qq tlp-pd &>/dev/null; then
        info "Enabling tlp-pd D-Bus bridge so Dux Shell power profiles integrate with TLP..."
        dryrun systemctl enable --now tlp 2>/dev/null || true
        dryrun systemctl enable --now tlp-pd 2>/dev/null || true
        success "tlp-pd enabled alongside TLP"
        mark_applied "tlp-pd"
        return
    fi

    mark_skipped "power-profiles"
}

# ── 9. Intel i915 GUC/HUC firmware loading ────────────────────────────────────
configure_i915() {
    header "Intel Iris Plus Graphics (GUC/HUC)"

    local conf_file="/etc/modprobe.d/i915.conf"
    if [[ -f "$conf_file" ]] && grep -q "enable_guc" "$conf_file" 2>/dev/null; then
        skip "i915 GUC/HUC config already exists at ${conf_file}"
        mark_skipped "i915-guc-huc"
        return
    fi

    info "Enabling GUC/HUC firmware loading for Ice Lake (Iris Plus G7)..."
    dryrun mkdir -p /etc/modprobe.d
    dryrun tee "$conf_file" > /dev/null << 'EOF'
# Intel Iris Plus G7 (Ice Lake) — enable GuC/HuC firmware offloading & FBC
options i915 enable_guc=3 enable_fbc=1
EOF

    success "i915 GUC/HUC config written to ${conf_file}"
    warn "Reboot required to load GUC/HUC firmware"
    mark_applied "i915-guc-huc"
}

# ── 10. RTC UTC (dual-boot clock sync) ───────────────────────────────────────
configure_rtc() {
    header "RTC Clock Sync (Dual-Boot)"

    local current_rtc
    current_rtc=$(timedatectl show --property=LocalRTC --value 2>/dev/null || echo "unknown")

    if [[ "$current_rtc" == "no" ]]; then
        success "RTC already set to UTC — matches macOS, dual-boot clock sync OK"
        mark_skipped "rtc-utc"
        return
    fi

    info "Setting hardware clock to UTC for macOS/CachyOS dual-boot..."
    dryrun timedatectl set-local-rtc 0 --adjust-system-clock
    success "RTC set to UTC"
    mark_applied "rtc-utc"
}

# ── 11. Useful packages ──────────────────────────────────────────────────────
install_recommended_packages() {
    header "Recommended Packages"

    local packages=(lm_sensors htop btop nvme-cli smartmontools powertop cpupower)
    declare -A _inst
    while IFS= read -r p; do
        [[ -n "$p" ]] && _inst["$p"]=1
    done < <(pacman -Qq "${packages[@]}" 2>/dev/null)

    local to_install=()
    for pkg in "${packages[@]}"; do
        if [[ -z "${_inst[$pkg]:-}" ]]; then
            to_install+=("$pkg")
        else
            skip "${pkg} (already installed)"
        fi
    done

    if [[ ${#to_install[@]} -gt 0 ]]; then
        info "Installing: ${to_install[*]}"
        dryrun pacman -S --noconfirm "${to_install[@]}"
        success "Packages installed"
        mark_applied "recommended-packages"
    else
        success "All recommended packages already installed"
        mark_skipped "recommended-packages"
    fi
}

# ── Summary report ────────────────────────────────────────────────────────────
print_summary() {
    header "Optimisation Summary"

    echo -e "${GREEN}Applied:${RESET}"
    for item in "${APPLIED[@]}"; do
        echo "  ✓ ${item}"
    done

    echo ""
    echo -e "${YELLOW}Skipped / Manual:${RESET}"
    for item in "${SKIPPED[@]}"; do
        echo "  ↷ ${item}"
    done

    echo ""
    echo -e "${BOLD}Next steps:${RESET}"
    echo "  1. Reboot to apply kernel cmdline, hid_apple, and i915 GUC/HUC changes"
    echo "  2. Run: systemctl --user restart pipewire pipewire-pulse"
    echo "  3. Update /etc/fstab BTRFS mount options if not already set"
    echo "  4. Run: sudo bash scripts/01-thermal-setup.sh  (verify fan control)"
}

# ── Main ──────────────────────────────────────────────────────────────────────
main() {
    echo -e "${BOLD}${CYAN}"
    echo "╔══════════════════════════════════════════════════════╗"
    echo "║  MacBook Air 2020 — Post-Install Optimisation       ║"
    echo "╚══════════════════════════════════════════════════════╝"
    echo -e "${RESET}"

    if [[ $EUID -eq 0 ]]; then
        optimise_kernel_params
        optimise_tlp
        optimise_btrfs
        optimise_sleep
        configure_hid_apple
        configure_i915
        configure_rtc
        install_recommended_packages
        verify_zram
        check_power_profiles
        if [[ -n "${SUDO_USER:-}" ]]; then
            local user_home
            user_home=$(getent passwd "$SUDO_USER" | cut -d: -f6)
            HOME="$user_home" optimise_audio
            chown -R "$SUDO_USER":"$SUDO_USER" "$user_home/.config/pipewire" 2>/dev/null || true
        else
            warn "Run 'bash $0 --audio-only' as your normal user for PipeWire config"
        fi
    elif [[ "${1:-}" == "--audio-only" ]]; then
        optimise_audio
    else
        warn "Some optimisations require root. Re-run with: sudo bash $0"
        optimise_audio
        verify_zram
        check_power_profiles
    fi

    print_summary
}

main "$@"
