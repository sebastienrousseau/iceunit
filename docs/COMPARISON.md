<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Ecosystem Comparison

How `iceunit` compares to alternative methods for running Linux on the 2020
Intel MacBook Air (`MacBookAir9,1`, Apple T2 security chip).

## Comparison Matrix

| Dimension | `iceunit` (`v0.0.3`) | Stock CachyOS GUI ISO | Manual Arch + `t2linux` Wiki | Stock macOS on `MacBookAir9,1` |
| :--- | :--- | :--- | :--- | :--- |
| Installation path | Minimal TTY CachyOS + `bash install.sh` | Calamares GUI desktop selection | Manual `pacstrap` + 15+ wiki pages | Pre-installed Apple OS |
| T2 kernel bridge | Dual `apple_bce` and modular `t2bce_*` | Depends on ISO kernel build | Manual `mkinitcpio` module configuration | Native Apple BridgeOS |
| Thermal curve (`i5-1030NG7`) | `mbpfan` runs 2nd + `thermald` RAPL cap + `t2fanrd` guard | Passive until thermal throttle | Manual daemon selection and tuning | Late-spinning Apple silent fan curve |
| Broadcom `BCM4377b` Wi-Fi | `macos-cache`, `live-iso`, auto-heal + `0x82000` + `iwd` | Firmware missing on fresh ISO; `wpa_supplicant` default | Manual `firmware.sh` + separate backend config | Native macOS driver |
| Wayland Retina `1.6x` UX | Pre-validated Niri KDL + `dux-shell` + `xwayland-satellite` + Ghostty | Manual scaling + mixed XWayland blur | Unconfigured | Native HiDPI |
| Power profiles | `tlp` (`USB_AUTOSUSPEND=0`) + `tlp-pd` D-Bus slider | `power-profiles-daemon` (lacks T2 USB autosuspend guard) | Manual TLP tuning | Native macOS power management |
| Idle RAM after cold boot | ~480-650 MB (`greetd` + Niri + `dux-shell`) | ~1.4-1.8 GB (GNOME / Plasma) | Varies by manual choice | ~2.8-3.5 GB |
| Automated test verification | 335+ BATS + Go unit/fuzz + Arch Docker + `99-verify-install.sh` | None for T2 quirks | None | N/A |

## Summary of Trade-Offs

- Choose **`iceunit`** when you own a `MacBookAir9,1` and want an auditable,
  test-backed, keyboard-driven Wayland workstation where every T2 hardware quirk
  (Wi-Fi offload drops, VHCI keyboard sleep, fan curves, Retina scaling, and
  BTRFS mount flags) converges in one command.
- Choose **Manual Arch + `t2linux` Wiki** when you own a different T2 model
  (such as a 16-inch `MacBookPro16,1` with discrete AMD dGPU switching) or want
  a different desktop environment such as KDE Plasma or Sway.
- Keep a **40-50 GB macOS partition** alongside `iceunit` so Apple BridgeOS / T2
  firmware updates remain available when Apple ships security updates.
