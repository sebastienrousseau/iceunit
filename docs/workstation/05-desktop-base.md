---
description: 05-desktop-base.sh installs and enables the Wayland desktop foundation — Niri, Dux Shell (dux-shell), xwayland-satellite, greetd + tuigreet, NetworkManager with iwd, PipeWire, fonts, fwupd, microcode, Bluetooth, and timers.
verifiedOn: 2026-12-29
---

# 05-desktop-base.sh

**Status: Recommended**

Installs and enables the complete Wayland desktop foundation for the MacBook Air 2020 (`MacBookAir9,1`) using packages exclusively from official Arch/CachyOS `extra` repositories.

## Usage

```bash
sudo bash workstation/05-desktop-base.sh [--dry-run] [--yes] [--help]
```

| Flag | Description |
|---|---|
| `--dry-run` | Preview all actions without modifying the system |
| `--yes` | Run non-interactively (used by the Go installer) |
| `--help` | Show usage information and exit |

## What It Does

1. **Niri + Dux Shell Stack** — installs `niri`, `dux-shell` (`dms`), `xwayland-satellite`, `xorg-xwayland`, `greetd`, `greetd-tuigreet`, `xdg-desktop-portal`, `xdg-desktop-portal-gnome`, `xdg-desktop-portal-gtk`, `gnome-keyring`, `libsecret`, `wl-clipboard`, `cliphist`, `wtype`, `brightnessctl`, `matugen`, `cava`, `qt6-multimedia-ffmpeg`, and `qt6ct`.
2. **NetworkManager + `iwd` Backend** — installs `networkmanager` and `iwd`, writes `/etc/NetworkManager/conf.d/wifi_backend.conf` (`wifi.backend=iwd` for Broadcom BCM4377b stability), and enables both services.
3. **Audio Stack (PipeWire)** — installs `pipewire`, `pipewire-pulse`, and `wireplumber`.
4. **XDG Directories & Backlight Permissions** — initialises XDG folders via `xdg-user-dirs-update` and adds the desktop user to the `video` and `input` groups so `brightnessctl` can control display and keyboard backlights without `sudo`.
5. **Fonts** — installs `noto-fonts`, `noto-fonts-emoji`, `ttf-dejavu`, `ttf-liberation`, and `ttf-jetbrains-mono-nerd`.
6. **Firmware Updates & Microcode** — installs and enables `fwupd.service` and `intel-ucode`.
7. **System Timers & Maintenance** — installs `pacman-contrib` and enables `fstrim.timer` and `paccache.timer`.
8. **Bluetooth** — installs `bluez` and `bluez-utils` and enables `bluetooth.service`.
9. **Greetd + Tuigreet & Lid Suspend** — disables conflicting display managers (`gdm`, `sddm`, `lightdm`, `ly`), configures `/etc/greetd/config.toml` to launch `niri-session` via `tuigreet`, configures `pam_gnome_keyring.so` in `/etc/pam.d/greetd`, sets `/etc/systemd/logind.conf.d/10-macbook-lid.conf` (`HandleLidSwitch=suspend`), and enables `greetd.service`.

## Files Modified

| Path | Purpose |
|---|---|
| `/etc/NetworkManager/conf.d/wifi_backend.conf` | Configures `iwd` as NetworkManager Wi-Fi backend |
| `/etc/greetd/config.toml` | Configures `tuigreet` launching `niri-session` |
| `/etc/pam.d/greetd` | Unlocks `gnome-keyring` automatically on login |
| `/etc/systemd/logind.conf.d/10-macbook-lid.conf` | Suspends on MacBook Air lid close |

::: tip Source
View the full source on [GitHub](https://github.com/sebastienrousseau/iceunit/blob/main/workstation/05-desktop-base.sh).
:::
