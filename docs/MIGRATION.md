<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Migration Guide

How to migrate an existing `MacBookAir9,1` installation from **Iceunit
`<= v0.0.2` (GNOME + GDM)** or a **manual Arch / `t2linux` setup** to **Iceunit
`v0.0.3` (Niri + Dux Shell + `greetd-tuigreet`)**.

## Summary of Changes in `v0.0.3`

| Area | `<= v0.0.2` / Legacy | `v0.0.3` |
| :--- | :--- | :--- |
| Compositor & Shell | GNOME (`gnome-shell`) + 6 extensions | **Niri** + **Dux Shell (`dux-shell` / `dms`)** + `xwayland-satellite` |
| Display Manager | `gdm.service` | **`greetd.service`** + **`greetd-tuigreet`** (`niri-session`) |
| Wi-Fi Backend | `wpa_supplicant` + default `brcmfmac` | **`iwd`** backend + `brcmfmac` `feature_disable=0x82000` |
| Power Profiles D-Bus | `tlp` only (manual CLI) | **`tlp` + `tlp-pd`** (Dux Shell Control Center power slider) |
| T2 Kernel Module Checks | `apple_bce` only | Dual **`apple_bce`** and modular **`t2bce_*`** |
| Screenshot Tooling | `gnome-screenshot`, `extension-manager` | **`grim`**, **`slurp`**, and Niri built-in screenshot portal |
| Unix Install Contract | `Makefile` `install` ran live setup | `GNUmakefile` `install` stages FHS tree; `bash install.sh` / `make provision` runs live setup |

## Step-by-Step Upgrade from Iceunit `<= v0.0.2` (GNOME)

1. **Pull `v0.0.3` and preview changes**:

   ```bash
   cd ~/iceunit
   git pull --ff-only
   bash install.sh --dry-run
   ```

2. **Disable GDM before enabling `greetd`** (if `gdm.service` is currently
   enabled):

   ```bash
   sudo systemctl disable gdm.service
   ```

3. **Run the unified `v0.0.3` installer** from a TTY (`Ctrl + Alt + F3`) so the
   display manager transition does not interrupt a live graphical terminal:

   ```bash
   bash install.sh
   ```

4. **Verify all 40+ hardware and desktop checks pass, then reboot**:

   ```bash
   bash scripts/99-verify-install.sh
   sudo reboot
   ```

5. **Optional cleanup of legacy GNOME packages** after confirming Niri + Dux
   Shell login works:

   ```bash
   sudo pacman -Rns gdm gnome-shell gnome-screenshot extension-manager
   ```

## Migrating from Manual `t2linux` / Stock CachyOS

1. Disable conflicting thermal or power daemons if manually installed
   (`t2fanrd.service` and `power-profiles-daemon.service`; `01-thermal-setup.sh`
   and `03-optimise.sh` also guard against both automatically).
2. If you already maintain a custom `~/.config/niri/config.kdl`, `10-niri-setup.sh`
   backs it up to `~/.config/niri/config.kdl.bak` before deploying the
   Iceunit-managed `MacBookAir9,1` configuration, and preserves any existing
   non-empty `~/.config/niri/dms/outputs.kdl` unless `--force` is passed.
