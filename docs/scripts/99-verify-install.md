---
description: Comprehensive system health audit for Iceunit. Verifies packages, services, kernel parameters, firmware, and storage mounts.
verifiedOn: 2026-04-01
---

# System Health Audit

**Status: Recommended**

The `99-verify-install.sh` script validates the full system configuration of your MacBook Air 2020.

## Audit Categories

### 1. Package Verification
Scans the local `pacman` database to ensure every required dependency from the `00-system-init` phase is present and accounted for.

### 2. Desktop & Service Health
Verifies the Wayland desktop stack and background daemons:
- **Niri & Dux Shell**: Confirms `niri`, `dux-shell`, `xwayland-satellite`, `greetd` + `greetd-tuigreet`, `xdg-desktop-portal-gnome`, `~/.config/niri/config.kdl`, and `niri.service.wants/dms.service`.
- **Thermal Control**: Checks if `mbpfan` is actively managing your fans.
- **Power Management**: Confirms `TLP` and `tlp-pd` are active.
- **Network**: Verifies `NetworkManager` and the `iwd` Wi-Fi backend (`/etc/NetworkManager/conf.d/wifi_backend.conf`).
- **Security**: Ensures the `UFW` firewall is protecting your network.
- **Containers**: Validates that `Docker` or `Podman` is ready for dev work.

### 3. Hardware Optimisation
Inspects configuration files and the active kernel state:
- **T2 Bridge & Compatibility**: Checks for `apple_bce` or `t2bce`, `intel_idle.max_cstate=4`, `/etc/modprobe.d/brcmfmac.conf`, and `/etc/modprobe.d/hid_apple.conf`.
- **Sleep Mode**: Confirms `deep` sleep is the default.
- **GPU Offload**: Verifies i915 GUC/HUC firmware offloading is configured.
- **Clock Sync**: Confirms RTC is set to UTC to match macOS.
- **Performance**: Validates Ice Lake-specific `sysctl` tweaks.

### 4. Firmware & Storage
- **BCM4377b**: Ensures Wi-Fi and Bluetooth firmware files are in the correct directory.
- **Code Vault**: Checks for the existence of the LUKS2 image and confirms it is mounted at `~/Code`.

## Running

```bash
make verify                                   # Standard audit
bash scripts/99-verify-install.sh --auto-fix  # Auto-fix failed checks
```

| Flag | Description |
|---|---|
| `--auto-fix` | Automatically run the relevant fix scripts for any failed checks |
| `--help` | Show usage information and exit |

## Visual Indicators

| Icon | Meaning | Action |
|---|---|---|
| **`✓`** (Green) | Active & Healthy | None |
| **`>`** (Purple) | Pending Success | **Reboot required** to apply changes. |
| **`✗`** (Red) | Failed / Missing | Run `sudo make install` to fix. |

## Prerequisites

- Root access for `--auto-fix` mode (read-only audit runs without root).

::: tip Source
View the full source on [GitHub](https://github.com/sebastienrousseau/iceunit/blob/main/scripts/99-verify-install.sh).
:::
