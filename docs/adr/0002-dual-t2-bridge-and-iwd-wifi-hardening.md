<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# ADR 0002: Dual apple_bce / t2bce Support, Broadcom 0x82000 + iwd, and tlp-pd

- **Status**: Accepted
- **Date**: 2026-12-29
- **Deciders**: Sebastien Rousseau

## Context

Three hardware regressions commonly break Linux installations on the 2020 Intel
T2 MacBook Air (`MacBookAir9,1`):

1. **Kernel Module Renaming**: CachyOS and `linux-t2` kernels expose the T2
   VHCI/audio bridge either as monolithic `apple_bce` or modular `t2bce_core`,
   `t2bce_vhci`, and `t2bce_audio`. Hardcoding `apple_bce` alone caused false
   preflight warnings and broken suspend hooks on modular kernels.
2. **Broadcom `BCM4377b` (`fiji`) Instability**: Under default `brcmfmac`
   offload flags and `wpa_supplicant`, 5 GHz WPA2/WPA3 associations drop
   repeatedly or fail to roam after sleep, and fresh CachyOS ISOs cannot ship
   Apple's redistributable-restricted NVRAM blobs.
3. **Power Daemon Contention**: Desktop shells expect `net.hadess.PowerProfiles`
   on D-Bus, but `power-profiles-daemon` conflicts with `tlp` (which is required
   on T2 MacBooks to enforce `USB_AUTOSUSPEND=0` on the internal VHCI keyboard
   and trackpad).

## Decision

1. Inspect and support **both `apple_bce` and `t2bce`** across `installer/main.go`,
   `macbook-suspend-fix.service` (`03-optimise.sh`), `08-maintenance.sh`, and
   `99-verify-install.sh`, without unloading `brcmfmac` during suspend.
2. Implement three-stage Wi-Fi firmware lifecycle support in
   `02-wifi-firmware.sh` (`macos-cache`, `live-iso`, and unattended `--yes`
   auto-heal with SHA-256 verification), write `/etc/modprobe.d/brcmfmac.conf`
   (`options brcmfmac feature_disable=0x82000`), and configure NetworkManager to
   use **`iwd`** (`/etc/NetworkManager/conf.d/wifi_backend.conf`).
3. Pair **`tlp`** with **`tlp-pd`** (`tlp-pd.service`) so Dux Shell Control
   Center switches power profiles over D-Bus while preserving TLP's T2 USB
   autosuspend protection.

## Consequences

- **Positive**: Seamless upgrades across CachyOS kernel transitions; reliable
  5 GHz Wi-Fi and instant post-sleep reconnects; native Dux Shell power slider
  with zero keyboard/trackpad USB autosuspend freezes.
- **Negative / Trade-offs**: `iwd` replaces `wpa_supplicant` as NetworkManager's
  Wi-Fi backend (`802.1X` enterprise profiles using legacy `wpa_supplicant`-only
  options may require standard `iwd` equivalents).
