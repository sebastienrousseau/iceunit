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

Field-tested scripts and workstation automation for installing and optimising [CachyOS](https://cachyos.org) with the [Niri](https://github.com/YaLTeR/niri) scrollable-tiling Wayland compositor, [Dux Shell (`dux-shell`)](https://duxlabs.dev), and `greetd` + `tuigreet` on the 2020 Intel MacBook Air (`MacBookAir9,1`) with Apple T2 Security Chip. Full documentation is available at **[iceunit.com](https://iceunit.com/)**.

---

## Hardware & Desktop Compatibility

| Component | Status | Notes |
|---|---|---|
| Wayland Compositor (Niri) | Working | Native 2560x1600 @ 1.6x Retina scaling + `xwayland-satellite` |
| Desktop Shell (`dux-shell`) | Working | Material 3 dynamic theming, Spotlight, notifications, lock, OSD |
| Login Greeter (`greetd`) | Working | `greetd-tuigreet` launching `niri-session` with PAM keyring unlock |
| Wi-Fi (BCM4377b `fiji`) | Working | `brcmfmac` (`feature_disable=0x82000`) + `iwd` NetworkManager backend |
| Bluetooth (BRCM4377) | Working | `hci_bcm4377` + `bluez` |
| Audio (T2) | Working | `apple_bce` / `t2bce` + PipeWire + `apple-t2-audio-config` |
| Keyboard / Backlight | Working | `apple_bce` / `t2bce`, `hid_apple` (`fnmode=1`), `brightnessctl` |
| Trackpad (Force Touch) | Working | `libinput` tap, natural scroll, disable-while-typing, clickfinger |
| Graphics (Iris Plus G7) | Working | `i915` hardware acceleration + GuC/HuC firmware offload |
| Power & Fan Control | Working | `mbpfan` (`APP0001:00`) + `tlp` + `tlp-pd` D-Bus power profiles |
| NVMe & Vault | Working | BTRFS async TRIM (`discard=async`) + LUKS2 encrypted `~/Code` vault |
| Sleep / Wake & Lid Close | Working | `dms` lock on lid close + `logind` suspend + T2 bridge resume service |
| Webcam | Partial | Staging support depends on kernel version |
| Thunderbolt | Limited | USB-C charging, data, and DisplayPort Alt Mode work |
| Touch ID | Not supported | T2 Secure Enclave is inaccessible from Linux |

---

## Quick Start

On a fresh CachyOS installation (select **No Desktop** or **Niri** during CachyOS Calamares setup with the **Limine** bootloader and **linux-cachyos** kernel):

```bash
# 1. Install prerequisites
sudo pacman -Syu --needed go make git

# 2. Clone Iceunit
git clone https://github.com/sebastienrousseau/iceunit.git
cd iceunit

# 3. Run the interactive Iceunit (ICU) Bubble Tea installer
sudo make install

# 4. Audit system health and reboot into greetd -> Niri + Dux Shell
make verify
```

---

## Repository Structure

```
iceunit/
├── .github/                     # GitHub Actions CI workflows
├── docs/                        # VitePress documentation sources
├── installer/                   # Go + Bubble Tea interactive TUI installer
│   ├── main.go                  # TUI orchestrator source
│   ├── main_test.go             # Installer unit tests
│   └── go.mod                   # Go module definition
├── mise-plugins/                # Mise plugin infrastructure for AI tools
│   ├── ollama/bin/              # Ollama version manager
│   ├── claude-code/bin/         # Claude Code version manager
│   └── droid-factory/bin/       # Droid (Factory AI) version manager
├── scripts/                     # Core T2 MacBook Air hardware scripts
│   ├── 00-setup-vault.sh        # LUKS2 encrypted vault creation
│   ├── 00-system-init.sh        # Smart core package synchronisation
│   ├── 01-thermal-setup.sh      # mbpfan fan curve & thermald RAPL control
│   ├── 02-wifi-firmware.sh      # BCM4377b firmware, offload fix & iwd backend
│   ├── 03-optimise.sh           # Kernel cmdline, TLP + tlp-pd, audio, hid_apple, sleep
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
│   ├── 05-desktop-base.sh       # Niri, dux-shell, greetd-tuigreet, portals, fonts, timers
│   ├── 10-niri-setup.sh         # MacBookAir9,1 Retina 1.6x config.kdl & dms integration
│   ├── 00-ai-dev-workstation.sh # AI/LLM & developer stack
│   ├── 20-devops-tools.sh       # Kubernetes & cloud-native tools
│   ├── 30-security-tools.sh     # UFW firewall & secrets hardening
│   ├── 40-dotfiles-link.sh      # Symbolic configuration links
│   └── 50-mise-plugins.sh       # Mise plugin infrastructure
├── bootstrap-dotfiles.sh        # Dotfiles bootstrap helper
├── install.sh                   # Unified Iceunit (ICU) installer entry point
├── Makefile                     # Task runner for install, verify, and test
├── LICENSE                      # Dual license pointer (Apache-2.0 OR MIT)
├── LICENSE-APACHE               # Apache License 2.0
└── LICENSE-MIT                  # MIT License
```

## Core Hardware Scripts

| Script | Purpose | Status | Run As | Docs |
|---|---|---|---|---|
| `00-setup-vault.sh` | Create LUKS2 encrypted vault | Optional | `make vault` | [Reference](https://iceunit.com/scripts/00-setup-vault/) |
| `00-system-init.sh` | Smart package sync (`tlp-pd`, `iwd`, CLI) | **Mandatory** | `sudo make init` | [Reference](https://iceunit.com/scripts/00-system-init/) |
| `01-thermal-setup.sh` | Fix fan/thermal control (`mbpfan`) | **Mandatory** | `make thermal` | [Reference](https://iceunit.com/scripts/01-thermal-setup/) |
| `02-wifi-firmware.sh` | BCM4377b firmware, offload fix & `iwd` | **Mandatory** | `make wifi` | [Reference](https://iceunit.com/scripts/02-wifi-firmware/) |
| `03-optimise.sh` | Kernel, `tlp-pd`, PipeWire, `hid_apple`, sleep | Recommended | `make optimise` | [Reference](https://iceunit.com/scripts/03-optimise/) |
| `04-bootloader.sh` | Limine & boot management | Recommended | `make bootloader` | [Reference](https://iceunit.com/scripts/04-bootloader/) |
| `05-mount-vault.sh` | Unlock and mount vault | Optional | `make mount` | [Reference](https://iceunit.com/scripts/05-mount-vault/) |
| `06-unmount-vault.sh` | Lock and unmount vault | Optional | `make unmount` | [Reference](https://iceunit.com/scripts/06-unmount-vault/) |
| `07-install-apps.sh` | Wayland application suite | Recommended | `make apps` | [Reference](https://iceunit.com/scripts/07-install-apps/) |
| `08-maintenance.sh` | Periodic maintenance | Recommended | `make maintenance` | [Reference](https://iceunit.com/scripts/08-maintenance/) |
| `99-verify-install.sh` | System health audit | Recommended | `make verify` | [Reference](https://iceunit.com/scripts/99-verify-install/) |

All scripts support `DRY_RUN=1` to preview changes and `--help` for usage information.

## Workstation Scripts

| Script | Purpose | Status | Run As | Docs |
|---|---|---|---|---|
| `05-desktop-base.sh` | Niri, Dux Shell, `greetd-tuigreet`, Portals & Fonts | **Recommended** | `make desktop` | [Reference](https://iceunit.com/workstation/05-desktop-base/) |
| `10-niri-setup.sh` | `MacBookAir9,1` Retina 1.6x `config.kdl` & DMS Setup | **Recommended** | `make niri` | [Reference](https://iceunit.com/workstation/10-niri-setup/) |
| `00-ai-dev-workstation.sh` | AI/LLM & Dev Stack | Optional | `make ai-dev` | [Reference](https://iceunit.com/workstation/00-ai-dev-workstation/) |
| `20-devops-tools.sh` | K8s & Terraform Stack | Optional | `make devops` | [Reference](https://iceunit.com/workstation/20-devops-tools/) |
| `30-security-tools.sh` | Firewall & Secrets | Optional | `make security` | [Reference](https://iceunit.com/workstation/30-security-tools/) |
| `40-dotfiles-link.sh` | Symbolic Config Links | Optional | `make dotfiles` | [Reference](https://iceunit.com/workstation/40-dotfiles-link/) |
| `50-mise-plugins.sh` | Mise Plugin Infrastructure | Optional | `make mise-plugins` | [Reference](https://iceunit.com/workstation/50-mise-plugins/) |

---

## Testing & Verification

```bash
make verify             # Run the Iceunit system health audit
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
