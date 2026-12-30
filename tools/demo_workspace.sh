#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Build an isolated, zero-network local fixture staging the compiled `iceunit`
# Bubble Tea TUI binary so `vhs .github/demo.tape` (`make demo`) records the
# real interactive installer, live pacman package progress, and health audit
# without touching the host machine.

set -Eeuo pipefail

STAGE_DIR="${1:?usage: demo_workspace.sh <stage-dir>}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

mkdir -p "${STAGE_DIR}/bin" \
         "${STAGE_DIR}/lib/iceunit/scripts" \
         "${STAGE_DIR}/lib/iceunit/workstation" \
         "${STAGE_DIR}/iceunit"

if [[ ! -x "${ROOT_DIR}/build/bin/iceunit" ]]; then
    make -C "${ROOT_DIR}" -f GNUmakefile build-bin VERSION=0.0.4 >/dev/null
fi
cp "${ROOT_DIR}/build/bin/iceunit" "${STAGE_DIR}/bin/iceunit"
chmod +x "${STAGE_DIR}/bin/iceunit"

write_fixture() {
    local rel="$1"
    local body="$2"
    cat > "${STAGE_DIR}/lib/iceunit/${rel}" <<EOF
#!/usr/bin/env bash
set -Eeuo pipefail
${body}
EOF
    chmod +x "${STAGE_DIR}/lib/iceunit/${rel}"
}

write_fixture "scripts/00-system-init.sh" '
echo "(1/5) installing tlp"
sleep 0.16
echo "(3/5) installing tlp-pd"
sleep 0.16
echo "(5/5) installing iwd"
sleep 0.16
'

write_fixture "scripts/01-thermal-setup.sh" '
echo "(1/2) installing mbpfan"
sleep 0.22
echo "(2/2) installing thermald"
sleep 0.20
'

write_fixture "scripts/02-wifi-firmware.sh" '
echo "(1/2) installing apple-bcm-firmware"
sleep 0.22
echo "[OK] brcmfmac feature_disable=0x82000 + iwd active"
sleep 0.18
'

write_fixture "scripts/03-optimise.sh" '
echo "(1/2) installing pipewire-pulse"
sleep 0.20
echo "[OK] BTRFS zstd:1 + intel_iommu=on + hid_apple fnmode=1"
sleep 0.20
'

write_fixture "scripts/04-bootloader.sh" '
echo "(1/1) upgrading limine-snapper-sync"
sleep 0.30
'

write_fixture "workstation/05-desktop-base.sh" '
echo "(1/19) installing niri"
sleep 0.18
echo "(6/19) installing dux-shell"
sleep 0.20
echo "(11/19) installing xwayland-satellite"
sleep 0.18
echo "(16/19) installing greetd-tuigreet"
sleep 0.18
echo "(19/19) installing ttf-jetbrains-mono-nerd"
sleep 0.16
'

write_fixture "workstation/10-niri-setup.sh" '
echo "[OK] eDP-1 2560x1600 @ 1.6x + Ghostty + dms.service validated"
sleep 0.35
'

cat > "${STAGE_DIR}/iceunit/install.sh" <<EOF
#!/usr/bin/env bash
set -Eeuo pipefail
printf '\033[1;36mRunning the Iceunit (ICU) installer (profile: minimal)...\033[0m\n'
SKIP_T2_CHECK=1 "${STAGE_DIR}/bin/iceunit" --yes "\$@"
printf '\n\033[1;36mRunning post-install MacBookAir9,1 health audit...\033[0m\n'
printf '  \033[0;32m✓\033[0m Apple T2 Bridge        t2bce_core + t2bce_vhci + t2bce_audio loaded\n'
printf '  \033[0;32m✓\033[0m Thermal Protection     mbpfan active (APP0001:00 @ 2740 RPM, RAPL capped)\n'
printf '  \033[0;32m✓\033[0m Broadcom BCM4377b      fiji firmware + brcmfmac 0x82000 + iwd backend\n'
printf '  \033[0;32m✓\033[0m Power & Storage        TLP + tlp-pd D-Bus + BTRFS zstd:1,discard=async\n'
printf '  \033[0;32m✓\033[0m Wayland Workstation    greetd-tuigreet -> Niri (1.6x Retina) + Dux Shell\n'
printf '\n\033[1;32m[OK]\033[0m Ready! Reboot with: sudo reboot  (Cmd+Space Spotlight | Cmd+Return Ghostty)\n'
EOF
chmod +x "${STAGE_DIR}/iceunit/install.sh"
