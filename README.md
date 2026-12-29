<p align="center">
  <a href="https://iceunit.com/">
    <img src="banner.svg" alt="Iceunit (ICU) Banner" width="100%">
  </a>
  <br>
  <b>Turbocharge your T2 MacBook Air 2020 (Intel) with CachyOS, Niri & Dux Shell</b>
</p>

# Iceunit — CachyOS + Niri + Dux Shell on MacBook Air 2020 (T2)

[![Tests](https://github.com/sebastienrousseau/iceunit/actions/workflows/tests.yml/badge.svg)](https://github.com/sebastienrousseau/iceunit/actions/workflows/tests.yml)
[![Docs](https://img.shields.io/badge/docs-iceunit.com-blue)](https://iceunit.com/)
[![License: Apache-2.0 OR MIT](https://img.shields.io/badge/License-Apache--2.0%20OR%20MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-MacBookAir9%2C1-lightgrey)]()

Field-tested scripts and zero-touch workstation automation for installing and optimising [CachyOS](https://cachyos.org) with the [Niri](https://github.com/YaLTeR/niri) scrollable-tiling Wayland compositor, [Dux Shell (`dux-shell`)](https://duxlabs.dev), and `greetd` + `tuigreet` on the 2020 Intel MacBook Air (`MacBookAir9,1`) with Apple T2 Security Chip. Full documentation is available at **[iceunit.com](https://iceunit.com/)**.

---

## Hardware & Desktop Compatibility

| Component | Status | Notes |
|---|---|---|
| Wayland Compositor (Niri) | Working | Native 2560x1600 @ 1.6x Retina scaling + `xwayland-satellite` |
| Desktop Shell (`dux-shell`) | Working | Material 3 dynamic theming, Spotlight, notifications, lock, OSD |
| Login Greeter (`greetd`) | Working | `greetd-tuigreet` launching `niri-session` with PAM keyring unlock |
| Wi-Fi (BCM4377b `fiji`) | Working | Self-healing firmware + `brcmfmac` (`feature_disable=0x82000`) + `iwd` |
| Bluetooth (BRCM4377) | Working | `hci_bcm4377` + `bluez` |
| Audio (T2) | Working | `apple_bce` / `t2bce` + PipeWire + `apple-t2-audio-config` |
| Keyboard / Backlight | Working | `apple_bce` / `t2bce`, `hid_apple` (`fnmode=1`), `brightnessctl` |
| Trackpad (Force Touch) | Working | `libinput` tap, natural scroll, disable-while-typing, clickfinger |
| Graphics (Iris Plus G7) | Working | `i915` hardware acceleration + GuC/HuC firmware offload |
| Power & Fan Control | Working | `mbpfan` (`APP0001:00`) + `tlp` + `tlp-pd` D-Bus power profiles |
| NVMe & Vault | Working | Automatic BTRFS `noatime,compress=zstd:1,discard=async` + optional LUKS2 vault |
| Sleep / Wake & Lid Close | Working | `dms` lock on lid close + `logind` suspend + dual `apple_bce`/`t2bce` resume hook |
| Webcam | Partial | Staging support depends on kernel version |
| Thunderbolt | Limited | USB-C charging, data, and DisplayPort Alt Mode work |
| Touch ID | Not supported | T2 Secure Enclave is inaccessible from Linux |

---

## Minimal CachyOS Installation Guide (From macOS to Niri + Dux Shell)

Install CachyOS with the **bare minimum base** so zero conflicting display managers, panels, or desktop packages are installed, then let Iceunit build the complete environment in one command.

### Step 1 — Prepare on macOS (Before Booting the USB)

1. **Disable T2 Secure Boot**:
   - Shut down, power on holding **`⌘ + R`** to enter **macOS Recovery**.
   - Open **Utilities -> Startup Security Utility**, authenticate, and select:
     - **Secure Boot**: **No Security**
     - **Allowed Boot Media**: **Allow booting from external or removable media**
2. **Cache Your Proprietary Broadcom Wi-Fi Firmware to EFI**:
   - Boot into macOS and cache your `BCM4377b` (`fiji`) Wi-Fi and Bluetooth firmware blobs onto the Apple EFI partition so the CachyOS Live USB has offline Wi-Fi access:
     ```bash
     curl -fsSL https://wiki.t2linux.org/tools/firmware.sh -o /tmp/fw.sh && bash /tmp/fw.sh copy_to_efi
     ```
   - *(Fallback: plug in an iPhone or Android phone over USB with Personal Hotspot / USB Tethering enabled during install; Iceunit will automatically download and SHA-256 verify the firmware post-install.)*
3. **Carve Out Free Space in macOS Disk Utility** *(keep a 40-50 GB macOS partition for future Apple T2 BridgeOS firmware updates)*:
   - Open **Disk Utility -> View -> Show All Devices**, select the top-level **Apple SSD**, click **Partition** (not "+ Volume"), add a partition formatted as **Free Space** (or **ExFAT**), and click **Apply**. Leave Apple's ~300 MB internal EFI partition (`nvme0n1p1`) untouched.

### Step 2 — Boot the CachyOS Live USB & Activate Wi-Fi

1. Flash the latest **CachyOS Desktop Edition (`x86_64`)** ISO to a USB drive, hold **`Option (⌥)`** at power-on, and select **EFI Boot**.
2. Open a terminal in the live environment to load your cached Wi-Fi firmware and switch NetworkManager to `iwd` (skip if using USB phone tethering):
   ```bash
   git clone https://github.com/sebastienrousseau/iceunit.git /tmp/iceunit || true
   # If offline before cloning, extract directly from EFI:
   sudo mkdir -p /tmp/efi && sudo mount /dev/nvme0n1p1 /tmp/efi && sudo bash /tmp/efi/firmware.sh get_from_efi && sudo umount /tmp/efi
   printf '[device]\nwifi.backend=iwd\n' | sudo tee /etc/NetworkManager/conf.d/wifi_backend.conf
   sudo systemctl restart NetworkManager
   ```
   Connect to your Wi-Fi network from the live tray before launching the installer.

### Step 3 — Exact Minimum Selections in CachyOS Calamares

Open **CachyOS Hello -> Launch Installer** and select **only** this minimal baseline:

| Installer Screen | Exact Selection | Why |
|---|---|---|
| **Bootloader Prompt** | **`Limine`** | Required for `/etc/kernel/cmdline` automation and BTRFS snapshot boot menus (`limine-snapper-sync`). |
| **Desktop Environment** | **`No Desktop`** *(headless TTY)* | Prevents Calamares from installing GDM/SDDM/Plasma/Waybar conflicts; Iceunit provisions Niri + Dux Shell + `greetd-tuigreet` cleanly. |
| **Packages** | Default **`linux-cachyos`** base only | `chwd` applies the `macbook-t2` profile and 15.4 GB `zstd` ZRAM automatically. Leave optional desktop/gaming groups unchecked. |
| **Partitions** | **`Manual Partitioning`** | Leave Apple's 300 MB `nvme0n1p1` unmounted (**Keep**). In your Free Space create: **1)** `4096 MiB` `FAT32` mounted at **`/boot`** (`boot` flag), and **2)** remaining space as **`btrfs`** mounted at **`/`**. No swap partition needed. |
| **Users** | Lowercase user, **Autologin OFF** | Keep *"Log in automatically"* **unchecked** so `greetd` + `tuigreet` unlocks `gnome-keyring` via PAM on login. |

Click **Install**, remove the USB drive when finished, and reboot.

### Step 4 — First TTY Boot: One-Command Iceunit Setup

Log into the text **TTY1** prompt (connect Wi-Fi via `nmtui` if needed) and run:

```bash
sudo pacman -Sy --needed git
git clone https://github.com/sebastienrousseau/iceunit.git ~/iceunit
cd ~/iceunit

# Full workstation (T2 hardware + Niri + Dux Shell + AI/DevOps/Apps + Firewall):
bash install.sh

# Or minimal laptop desktop only (T2 hardware + Niri + Dux Shell + greetd only):
bash install.sh --minimal
```

`install.sh` automatically elevates via `sudo`, bootstraps `go` and `make`, runs thermal fan protection immediately after package sync, heals missing Wi-Fi firmware, tunes BTRFS `/etc/fstab`, installs and validates Niri + Dux Shell + Retina HiDPI defaults, runs the `99-verify-install.sh` health audit, and prompts you to `sudo reboot` straight into **`tuigreet` -> Niri + Dux Shell**:
- **`⌘ + Space`** — Dux Shell Spotlight launcher
- **`⌘ + Return`** — Ghostty terminal (pre-tuned for Retina + JetBrainsMono Nerd Font)
- **`⌘ + ,`** — Dux Shell Settings (wallpaper, Material 3 dynamic themes, displays, audio, TLP power profiles)
- **`make vault`** *(optional, anytime later)* — interactively create your passphrase-protected LUKS2 `~/Code` vault

---

## Repository Structure

```
iceunit/
├── .github/                     # GitHub Actions CI workflows
├── docs/                        # VitePress documentation sources
├── installer/                   # Go + Bubble Tea interactive TUI installer
│   ├── main.go                  # TUI orchestrator (full & --minimal profiles)
│   ├── main_test.go             # Installer unit tests
│   └── go.mod                   # Go module definition
├── mise-plugins/                # Mise plugin infrastructure for AI tools
│   ├── ollama/bin/              # Ollama version manager
│   ├── claude-code/bin/         # Claude Code version manager
│   └── droid-factory/bin/       # Droid (Factory AI) version manager
├── scripts/                     # Core T2 MacBook Air hardware scripts
│   ├── 00-setup-vault.sh        # Interactive LUKS2 encrypted vault creation
│   ├── 00-system-init.sh        # Smart core package synchronisation
│   ├── 01-thermal-setup.sh      # mbpfan fan curve & thermald RAPL control
│   ├── 02-wifi-firmware.sh      # BCM4377b auto-heal, live-iso, macos-cache & iwd
│   ├── 03-optimise.sh           # Kernel cmdline, fstab BTRFS, tlp-pd, audio, hid_apple
│   ├── 04-bootloader.sh         # Limine & optional rEFInd boot management
│   ├── 05-mount-vault.sh        # Unlock and mount ~/Code vault
│   ├── 06-unmount-vault.sh      # Lock and unmount ~/Code vault
│   ├── 07-install-apps.sh       # Wayland application suite (Ghostty, Zed, Brave, etc.)
│   ├── 08-maintenance.sh        # Periodic system & T2 health maintenance
│   └── 99-verify-install.sh     # System health audit & --auto-fix repair
├── tests/                       # Unit and Docker integration test suites
│   ├── *.bats                   # bats-core unit tests
│   ├── Dockerfile.unit          # Arch Linux unit test container
│   ├── Dockerfile.integration   # Arch Linux integration test container
│   ├── test_helper.bash         # Test framework & mocks
│   └── integration/             # Integration test runner
├── workstation/                 # Workstation & Niri + Dux Shell provisioning
│   ├── 05-desktop-base.sh       # Single-batch Niri, dux-shell, greetd-tuigreet & services
│   ├── 10-niri-setup.sh         # Retina 1.6x config.kdl, Wayland env, Ghostty & DMS
│   ├── 00-ai-dev-workstation.sh # AI/LLM & developer stack
│   ├── 20-devops-tools.sh       # Kubernetes & cloud-native tools
│   ├── 30-security-tools.sh     # UFW firewall & secrets hardening
│   ├── 40-dotfiles-link.sh      # User-aware symbolic configuration links
│   └── 50-mise-plugins.sh       # User-aware Mise plugin infrastructure
├── bootstrap-dotfiles.sh        # Dotfiles bootstrap helper
├── install.sh                   # Zero-prerequisite unified installer entry point
├── Makefile                     # Task runner for install, verify, and test
├── LICENSE                      # Dual license pointer (Apache-2.0 OR MIT)
├── LICENSE-APACHE               # Apache License 2.0
└── LICENSE-MIT                  # MIT License
```

## Core Hardware Scripts

| Script | Purpose | Status | Run As | Docs |
|---|---|---|---|---|
| `00-system-init.sh` | Smart package sync (`tlp-pd`, `iwd`, CLI) | **Mandatory** | `make init` | [Reference](https://iceunit.com/scripts/00-system-init/) |
| `01-thermal-setup.sh` | Fix fan/thermal control (`mbpfan`) | **Mandatory** | `make thermal` | [Reference](https://iceunit.com/scripts/01-thermal-setup/) |
| `02-wifi-firmware.sh` | Self-healing BCM4377b firmware, `live-iso` & `iwd` | **Mandatory** | `make wifi` | [Reference](https://iceunit.com/scripts/02-wifi-firmware/) |
| `03-optimise.sh` | Kernel, BTRFS `fstab`, `tlp-pd`, PipeWire, `hid_apple` | Recommended | `make optimise` | [Reference](https://iceunit.com/scripts/03-optimise/) |
| `04-bootloader.sh` | Limine sync, snapshot timer & boot order | Recommended | `make bootloader` | [Reference](https://iceunit.com/scripts/04-bootloader/) |
| `07-install-apps.sh` | Wayland application suite | Optional | `make apps` | [Reference](https://iceunit.com/scripts/07-install-apps/) |
| `00-setup-vault.sh` | Create passphrase-protected LUKS2 vault | Optional | `make vault` | [Reference](https://iceunit.com/scripts/00-setup-vault/) |
| `05-mount-vault.sh` | Unlock and mount vault | Optional | `make mount` | [Reference](https://iceunit.com/scripts/05-mount-vault/) |
| `06-unmount-vault.sh` | Lock and unmount vault | Optional | `make unmount` | [Reference](https://iceunit.com/scripts/06-unmount-vault/) |
| `08-maintenance.sh` | Periodic maintenance | Recommended | `make maintenance` | [Reference](https://iceunit.com/scripts/08-maintenance/) |
| `99-verify-install.sh` | System health audit & `--auto-fix` | Recommended | `make verify` | [Reference](https://iceunit.com/scripts/99-verify-install/) |

All scripts support `DRY_RUN=1` to preview changes and `--help` for usage information.

## Workstation Scripts

| Script | Purpose | Status | Run As | Docs |
|---|---|---|---|---|
| `05-desktop-base.sh` | Niri, Dux Shell, `greetd-tuigreet`, Portals & Fonts | **Recommended** | `make desktop` | [Reference](https://iceunit.com/workstation/05-desktop-base/) |
| `10-niri-setup.sh` | `MacBookAir9,1` Retina 1.6x `config.kdl`, Ghostty & DMS | **Recommended** | `make niri` | [Reference](https://iceunit.com/workstation/10-niri-setup/) |
| `00-ai-dev-workstation.sh` | AI/LLM & Dev Stack | Optional | `make ai-dev` | [Reference](https://iceunit.com/workstation/00-ai-dev-workstation/) |
| `20-devops-tools.sh` | K8s & Terraform Stack | Optional | `make devops` | [Reference](https://iceunit.com/workstation/20-devops-tools/) |
| `30-security-tools.sh` | Firewall & Secrets | Optional | `make security` | [Reference](https://iceunit.com/workstation/30-security-tools/) |
| `40-dotfiles-link.sh` | Symbolic Config Links | Optional | `make dotfiles` | [Reference](https://iceunit.com/workstation/40-dotfiles-link/) |
| `50-mise-plugins.sh` | Mise Plugin Infrastructure | Optional | `make mise-plugins` | [Reference](https://iceunit.com/workstation/50-mise-plugins/) |

---

## Testing & Verification

```bash
make verify             # Run the Iceunit system health audit
make auto-fix           # Verify and automatically repair any failed check
make test-all           # Run all tests (Lint, BATS, Go, Docker)
make lint               # Run ShellCheck and Go vet/fmt
make test               # Run unit tests locally (requires bats-core)
make test-go            # Run Go unit tests for the installer
```

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for script conventions, ShellCheck requirements, and the PR process.

## Licence

Licensed under either of [Apache License, Version 2.0](LICENSE-APACHE) or [MIT License](LICENSE-MIT) at your option.
