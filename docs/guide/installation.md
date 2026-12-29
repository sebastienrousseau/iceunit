---
description: Step-by-step CachyOS + Niri + Dux Shell installation on the MacBook Air 2020 (MacBookAir9,1) using Calamares, Limine, and the Iceunit installer.
verifiedOn: 2026-12-29
---

# Running the Installer

## 1. Pre-Flight Wi-Fi in the CachyOS Live USB

Before opening Calamares in the CachyOS live ISO, ensure your Broadcom `BCM4377b` Wi-Fi firmware is loaded and NetworkManager uses `iwd` (or use iPhone/Android USB tethering):

```bash
# If you cached firmware to EFI from macOS beforehand:
sudo mkdir -p /tmp/apple-wifi-efi
sudo mount /dev/nvme0n1p1 /tmp/apple-wifi-efi
sudo bash /tmp/apple-wifi-efi/firmware.sh get_from_efi
sudo umount /tmp/apple-wifi-efi

# Switch live NetworkManager to iwd for stable T2 Wi-Fi
sudo mkdir -p /etc/NetworkManager/conf.d
printf '[device]\nwifi.backend=iwd\n' | sudo tee /etc/NetworkManager/conf.d/wifi_backend.conf
sudo systemctl restart NetworkManager
```

## 2. CachyOS Hello / Calamares

Open **CachyOS Hello** and click **Install System** to launch Calamares:

1. **Bootloader** — choose **Limine** (required for automatic BTRFS snapshot boot entries via `limine-snapper-sync`).
2. **Location & Keyboard** — choose your timezone, locale, and US Apple keyboard layout (`apple_bce` / `t2bce` drives the internal keyboard and trackpad automatically).
3. **Desktop Environment** — select **No Desktop** (minimal base) or **Niri**. Iceunit installs and configures the complete **Niri + Dux Shell (`dux-shell`) + `greetd-tuigreet`** stack cleanly on first boot, overwriting any stock Waybar skeleton config with a backup.
4. **Partitions** — choose **Manual partitioning** for macOS dual-boot:
   - Select your existing EFI System Partition (`nvme0n1p1`), mount at `/boot`, and **do not format**.
   - Format your Linux root partition as **BTRFS**.
5. **Users** — create your user account (lowercase username, no spaces) and click **Install**.

::: warning Do not format the EFI partition
The EFI partition (`nvme0n1p1`) contains Apple and macOS boot firmware. Mount it at `/boot` without formatting.
:::

## 3. First Boot & Iceunit Automated Setup

Reboot, select **CachyOS** in Limine, and log in at the TTY (or terminal):

::: danger Run Iceunit immediately after first boot
Without `mbpfan`, the MacBook Air 2020 CPU can hit 100°C at idle fan speeds. `sudo make install` configures `mbpfan` automatically near the start of the run.
:::

```bash
# 1. Update packages and install build prerequisites
sudo pacman -Syu --needed go make git

# 2. Clone Iceunit
git clone https://github.com/sebastienrousseau/iceunit.git
cd iceunit

# 3. Run the interactive Iceunit installer (hardware + Niri + Dux Shell + apps)
sudo make install

# 4. Verify every hardware, service, and Niri + Dux Shell check passes
make verify

# 5. Reboot into greetd (tuigreet) -> Niri + Dux Shell
sudo reboot
```

On reboot, `tuigreet` appears on VT1 and launches `niri-session` automatically:
- Press **`⌘ + Space`** to open **Dux Shell Spotlight**
- Press **`⌘ + Return`** to open **Ghostty**
- Press **`⌘ + ,`** to open **Dux Shell Settings** (wallpaper, Material 3 dynamic themes, displays, audio, power profiles)
