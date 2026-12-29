---
description: Step-by-step minimal CachyOS + Niri + Dux Shell installation on the MacBook Air 2020 (MacBookAir9,1) using Calamares, Limine, and the zero-prerequisite Iceunit installer.
verifiedOn: 2026-12-29
---

# Running the Installer

## 1. Pre-Flight Wi-Fi in the CachyOS Live USB

Before opening Calamares in the CachyOS live ISO, load your cached Broadcom `BCM4377b` Wi-Fi firmware and switch NetworkManager to `iwd` (or use iPhone/Android USB tethering, and Iceunit will download and verify the firmware post-install):

```bash
# If you cloned Iceunit onto your USB stick, one command sets up live Wi-Fi:
sudo bash scripts/02-wifi-firmware.sh live-iso

# Or manually from the cached Apple EFI partition:
sudo mkdir -p /tmp/apple-wifi-efi
sudo mount /dev/nvme0n1p1 /tmp/apple-wifi-efi
sudo bash /tmp/apple-wifi-efi/firmware.sh get_from_efi
sudo umount /tmp/apple-wifi-efi
printf '[device]\nwifi.backend=iwd\n' | sudo tee /etc/NetworkManager/conf.d/wifi_backend.conf
sudo systemctl restart NetworkManager
```

## 2. Minimal CachyOS Calamares Selections

Open **CachyOS Hello** -> **Launch Installer** and select **only** the minimal base so Iceunit owns the desktop and hardware configuration without conflicts:

1. **Bootloader Prompt** — choose **`Limine`** (required for `/etc/kernel/cmdline` management and automatic BTRFS snapshot boot entries via `limine-snapper-sync`).
2. **Location & Keyboard** — select your timezone, locale, and **English (US)** keyboard layout.
3. **Desktop Environment** — select **`No Desktop`** (headless TTY base). This avoids installing conflicting display managers, Waybar, or desktop bloat.
4. **Packages** — keep the default **`linux-cachyos`** kernel (`chwd` configures `macbook-t2` and 15.4 GB `zstd` ZRAM automatically). Leave optional desktop/gaming groups unchecked.
5. **Partitions** — choose **`Manual Partitioning`**:
   - **Recommended Dual-Boot Layout**: Leave Apple's 300 MB `nvme0n1p1` unmounted (**Keep**). In your Free Space, create a **`4096 MiB` `FAT32`** partition mounted at **`/boot`** (`boot` flag) and format the remaining space as **`btrfs`** mounted at **`/`**.
   - **Shared ESP Alternative**: Mount existing `nvme0n1p1` at `/boot` with **Keep (Do Not Format)** and `boot` flag, plus `btrfs` at `/`.
6. **Users** — create your lowercase user account and **leave "Log in automatically" unchecked** so `greetd` + `tuigreet` unlocks `gnome-keyring` via PAM.

::: warning Do not format Apple's EFI partition
Apple's original EFI partition (`nvme0n1p1`) contains T2 and macOS boot firmware. Leave it unformatted.
:::

## 3. First TTY Boot & One-Command Iceunit Setup

Reboot into CachyOS TTY1, log in, and run:

```bash
sudo pacman -Sy --needed git
git clone https://github.com/sebastienrousseau/iceunit.git ~/iceunit
cd ~/iceunit

# Full developer workstation (T2 hardware + Niri + Dux Shell + Apps/AI/DevOps/Security):
bash install.sh

# Or minimal laptop desktop (core T2 hardware + Niri + Dux Shell + greetd only):
bash install.sh --minimal
```

![Terminal recording of iceunit 0.0.3 running bash install.sh --minimal on MacBookAir9,1 with live Bubble Tea progress bar and post-install health audit](https://cloudcdn.pro/iceunit/v1/images/demo-0.0.3.gif)

`install.sh` automatically elevates via `sudo`, bootstraps `go` and `make`, runs `01-thermal-setup.sh` immediately after core package sync to keep CPU temperatures safe, auto-heals missing Wi-Fi firmware, tunes BTRFS `/etc/fstab`, configures Niri + Dux Shell + Ghostty Retina defaults, executes the `99-verify-install.sh` health audit, and prompts you to `sudo reboot` into **`tuigreet` -> Niri + Dux Shell**.

To create your optional passphrase-protected LUKS2 `~/Code` vault at any time after logging into Niri:

```bash
cd ~/iceunit && make vault
```
