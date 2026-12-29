<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

<p align="center">
  <a href="https://iceunit.com/">
    <img src="https://cloudcdn.pro/iceunit/v1/logos/iceunit-0.0.3.svg" alt="iceunit logo" width="128" />
  </a>
</p>

<h1 align="center">iceunit</h1>

<p align="center">
  Zero-touch T2 hardware enablement, self-healing Broadcom Wi-Fi, thermal safety, and Retina 1.6x Niri + Dux Shell Wayland workstation provisioning for CachyOS on the 2020 Intel MacBook Air (<code>MacBookAir9,1</code>).
</p>

<p align="center">
  <a href="https://github.com/sebastienrousseau/iceunit/actions/workflows/tests.yml"><img src="https://img.shields.io/github/actions/workflow/status/sebastienrousseau/iceunit/tests.yml?branch=main&style=for-the-badge&logo=github&label=Build" alt="Build" height="28" /></a>
  <a href="https://github.com/sebastienrousseau/iceunit/releases"><img src="https://img.shields.io/badge/release-v0.0.3-fc8d62?style=for-the-badge&color=fc8d62&logo=github" alt="Release" height="28" /></a>
  <a href="https://iceunit.com/"><img src="https://img.shields.io/badge/docs-iceunit.com-555555?style=for-the-badge&labelColor=555555&logo=markdown" alt="Docs" height="28" /></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/sebastienrousseau/iceunit"><img src="https://img.shields.io/ossf-scorecard/github.com/sebastienrousseau/iceunit?style=for-the-badge&label=OpenSSF%20Scorecard&logo=openssf" alt="OpenSSF Scorecard" height="28" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache--2.0_OR_MIT-blue.svg?style=for-the-badge" alt="License: Apache-2.0 OR MIT" height="28" /></a>
  <a href="docs/POLICIES.md"><img src="https://img.shields.io/badge/go-1.25+-00ADD8.svg?style=for-the-badge&logo=go" alt="Go 1.25 or later" height="28" /></a>
</p>

<p align="center">
  <img src="https://cloudcdn.pro/iceunit/v1/images/demo-0.0.3.gif" alt="Terminal recording of iceunit 0.0.3 running bash install.sh --minimal on a MacBookAir9,1 TTY: Bubble Tea progress bar configuring 7 T2 hardware and Niri + Dux Shell modules followed by a green post-install health audit" width="100%" />
</p>

---

## Contents

**Getting started**

- [Install](#install) - pre-built binaries, distro packages, source build, or one-command bootstrap
- [Requirements](#requirements) - target hardware (`MacBookAir9,1`), CachyOS base, and minimum toolchain policy
- [Quick Start](#quick-start) - minimal CachyOS installation guide from macOS to Niri + Dux Shell

**The iceunit ecosystem**

- [The iceunit ecosystem](#the-iceunit-ecosystem) - static Go TUI orchestrator, hardware scripts, workstation modules, and manual

**Reference**

- [Capabilities at a glance](#capabilities-at-a-glance) - `MacBookAir9,1` T2 hardware and Wayland desktop compatibility matrix
- [Ecosystem comparison](#ecosystem-comparison) - how `iceunit` compares to manual `t2linux` setup and stock desktops
- [Benchmarks](#benchmarks) - single-fork query batching, memory footprint, and TUI overhead
- [Features](#features) - thermal safety, self-healing Wi-Fi, Retina Niri + Dux Shell, and LUKS2 vault
- [Configuration](#configuration) - CLI flags, environment variables, and modular `Makefile` targets
- [Examples](#examples) - full workstation, minimal laptop profile, dry-run preview, and auto-fix audit

**Operational**

- [When not to use iceunit](#when-not-to-use-iceunit) - unsupported hardware and non-goals
- [Development](#development) - `make check`, BATS unit tests, Go fuzzing, and Arch Docker suites
- [Security](#security) - SSH-signed tags (`KEYS.asc`), SLSA provenance, Sigstore, SBOMs, and LUKS2 parameters
- [Documentation](#documentation) - architecture, ADRs, migration guide, packaging, and `iceunit.com`
- [Stability guarantees](#stability-guarantees) - `0.0.1` release increments, idempotence, and backup invariants
- [License](#license) - dual `Apache-2.0 OR MIT` grant

---

## Install

### From a Fresh CachyOS TTY Checkout (Recommended on Target Hardware)

```bash
sudo pacman -Sy --needed git
git clone https://github.com/sebastienrousseau/iceunit.git ~/iceunit
cd ~/iceunit
bash install.sh
```

`install.sh` auto-elevates via `sudo`, bootstraps `go` and `make` when absent on
a fresh headless CachyOS install, compiles and caches the TUI binary, runs every
module in thermal-safe order, and executes `scripts/99-verify-install.sh`.

### Pre-Built Static Release Archive

Download the verified static archive for `linux-amd64`, `linux-arm64`,
`darwin-amd64`, or `darwin-arm64` from
[GitHub Releases](https://github.com/sebastienrousseau/iceunit/releases) and
verify provenance per [`pkg/VERIFY.md`](pkg/VERIFY.md):

```bash
gh attestation verify iceunit-0.0.3-linux-amd64.tar.gz --owner sebastienrousseau
tar -xzf iceunit-0.0.3-linux-amd64.tar.gz
sudo make -C iceunit-0.0.3-linux-amd64 -f GNUmakefile PREFIX=/usr/local install
iceunit --version
```

### Distribution Packages & Unix `GNUmakefile` Contract

Native packaging recipes live under [`pkg/`](pkg/) for Arch Linux / CachyOS
(`pkg/aur/PKGBUILD`), Homebrew (`pkg/brew/iceunit.rb`), Debian/Ubuntu
(`pkg/deb/control`), Fedora/RHEL (`pkg/rpm/iceunit.spec`), and Nix
(`pkg/nix/package.nix`); see [`docs/packaging.md`](docs/packaging.md).
[Repology](https://repology.org/project/iceunit/versions) tracks package
availability across repositories.

---

## Requirements

- **Target Hardware**: 2020 Intel MacBook Air (`MacBookAir9,1`) with Apple T2
  Security Chip, 10th-Gen Intel Ice Lake CPU (`i3-1000NG4`, `i5-1030NG7`, or
  `i7-1060NG7`), Intel Iris Plus Graphics G7, and Broadcom `BCM4377b` (`fiji`).
- **Target OS**: CachyOS (`x86_64`) installed with the **Limine** bootloader,
  **BTRFS** root filesystem, and **No Desktop** (clean TTY baseline).
- **Network**: Cached Apple EFI firmware (`make wifi-macos`) or temporary USB
  phone tethering during initial installation.

### Minimum Toolchain Policy

| Toolchain / Component | Minimum Version | CI Tested | Policy |
| :--- | :--- | :--- | :--- |
| Go (`installer/go.mod`) | `1.25.0` | `1.25.0`, `stable` | Raising the floor is a documented change in `docs/POLICIES.md` |
| GNU Bash | `5.1` | `5.2` (Arch, Ubuntu), macOS `bash` | Required for `set -Eeuo pipefail` and associative arrays |
| CachyOS / Linux Kernel | `6.12+` (`6.19+` recommended) | Arch / CachyOS container | Supports both monolithic `apple_bce` and modular `t2bce_*` |
| ShellCheck (dev) | `0.10.0` (`0.12.0` recommended) | `0.12.0` / Ubuntu CI | Zero warnings including `SC2337` `pipefail` checks |
| BATS (`bats-core`, dev) | `1.11.0` | `1.11+` (Linux & macOS) | Required for `make test` (335+ unit tests) |
| Python (dev checks) | `3.11` | `3.11+` | Standard library only (`tools/*.py`) |

---

## Quick Start

Follow this four-step **Minimal CachyOS Installation Guide** to go from stock
macOS to a Retina-tuned **Niri + Dux Shell (`dux-shell`)** laptop without
conflicting display managers or manual config editing.

### Step 1: Prepare on macOS (Before Booting the USB)

1. **Disable T2 Secure Boot**:
   - Shut down and power on holding **`Command (⌘) + R`** to enter **macOS Recovery**.
   - Open **Utilities -> Startup Security Utility**, authenticate, and set
     **Secure Boot** to **No Security** and **Allowed Boot Media** to
     **Allow booting from external or removable media**.
2. **Cache Broadcom Wi-Fi Firmware to the Apple EFI Partition**:
   - In macOS Terminal, copy your `BCM4377b` Wi-Fi and Bluetooth firmware blobs
     to the EFI partition so the CachyOS Live USB works offline:

     ```bash
     curl -fsSL https://wiki.t2linux.org/tools/firmware.sh -o /tmp/fw.sh && bash /tmp/fw.sh copy_to_efi
     ```

   - Fallback: connect an iPhone or Android phone via USB tethering during
     install; `iceunit` automatically downloads and SHA-256 verifies the
     firmware on first boot.
3. **Partition Free Space in macOS Disk Utility**:
   - Keep a 40-50 GB macOS partition for future Apple T2 BridgeOS updates.
   - Open **Disk Utility -> View -> Show All Devices**, select the top-level
     **Apple SSD**, click **Partition**, add a **Free Space** (or **ExFAT**)
     slice, and leave Apple's 300 MB EFI partition (`nvme0n1p1`) untouched.

### Step 2: Boot the CachyOS Live USB & Activate Wi-Fi

1. Flash the **CachyOS Desktop Edition (`x86_64`)** ISO to USB, hold
   **`Option (⌥)`** at power-on, and choose **EFI Boot**.
2. Load the cached EFI firmware and switch NetworkManager to `iwd` (skip if
   using USB tethering):

   ```bash
   sudo mkdir -p /tmp/efi && sudo mount /dev/nvme0n1p1 /tmp/efi
   sudo bash /tmp/efi/firmware.sh get_from_efi && sudo umount /tmp/efi
   printf '[device]\nwifi.backend=iwd\n' | sudo tee /etc/NetworkManager/conf.d/wifi_backend.conf
   sudo systemctl restart NetworkManager
   ```

### Step 3: Select the Minimal Baseline in CachyOS Calamares

Open **CachyOS Hello -> Launch Installer** and choose **only** these options:

| Installer Screen | Exact Selection | Reason |
| :--- | :--- | :--- |
| **Bootloader** | **`Limine`** | Enables `/etc/kernel/cmdline` automation and BTRFS snapshot boot entries (`limine-snapper-sync`). |
| **Desktop Environment** | **`No Desktop`** (headless TTY) | Avoids GDM, SDDM, Plasma, or Waybar conflicts; `iceunit` installs Niri + Dux Shell + `greetd-tuigreet`. |
| **Packages** | Default **`linux-cachyos`** base | `chwd` configures the `macbook-t2` profile and ZRAM automatically. Leave optional desktop groups unchecked. |
| **Partitions** | **`Manual Partitioning`** | Keep `nvme0n1p1` untouched. In Free Space create: **1)** `4096 MiB` `FAT32` at `/boot` (`boot` flag), **2)** rest as `btrfs` at `/`. |
| **Users** | Lowercase username, **Autologin OFF** | Allows `greetd` + `tuigreet` to unlock `gnome-keyring` via PAM at login. |

### Step 4: First TTY Boot & One-Command Provisioning

Log into **TTY1** (`nmtui` connects Wi-Fi if needed) and run:

```bash
sudo pacman -Sy --needed git
git clone https://github.com/sebastienrousseau/iceunit.git ~/iceunit
cd ~/iceunit

# Full workstation (T2 hardware + Niri + Dux Shell + AI/DevOps/Apps + UFW):
bash install.sh

# Or minimal desktop (T2 hardware + Niri + Dux Shell + greetd only):
bash install.sh --minimal
```

Reboot with `sudo reboot` into **`tuigreet` -> Niri + Dux Shell**:

- **`⌘ + Space`**: Dux Shell Spotlight launcher
- **`⌘ + Return`**: Ghostty terminal (JetBrainsMono Nerd Font, Retina HiDPI)
- **`⌘ + ,`**: Dux Shell Control Center (Material 3 themes, audio, `tlp-pd` power profiles)

---

## The iceunit ecosystem

| Component | Path / Repo | Purpose |
| :--- | :--- | :--- |
| Static Go TUI Installer | [`installer/`](installer/) | Bubble Tea progress orchestrator, `--minimal` filter, T2 preflight, manpage and completion generator |
| Unified Bootstrap | [`install.sh`](install.sh) | Auto-`sudo`, Go/Make bootstrap on bare TTY, binary cache, post-install health audit |
| Core Hardware Modules | [`scripts/`](scripts/) | `mbpfan` thermal control, self-healing `BCM4377b` Wi-Fi, Ice Lake kernel/TLP/PipeWire tuning, Limine, LUKS2 vault, 40+ point verifier |
| Workstation Modules | [`workstation/`](workstation/) | Single-batch Niri + `dux-shell` + `greetd-tuigreet`, Retina `1.6x` KDL config, AI/LLM, DevOps, UFW/SOPS, dotfiles, `mise` |
| Mise AI Tool Plugins | [`mise-plugins/`](mise-plugins/) | ASDF/Mise version plugins for `ollama`, `claude-code`, and `droid-factory` |
| Distribution Recipes | [`pkg/`](pkg/), [`GNUmakefile`](GNUmakefile) | FHS install contract plus AUR, Homebrew, `.deb`, `.rpm`, and Nix packaging |
| Documentation Manual | <https://iceunit.com/> ([`iceunit.github.io`](https://github.com/sebastienrousseau/iceunit.github.io)) | Public documentation served via Cloudflare Workers |

---

## Capabilities at a glance

| Subsystem | Status | Implementation in `iceunit` |
| :--- | :--- | :--- |
| Wayland Compositor (Niri) | Working | `2560x1600` Retina `eDP-1` at `1.6` scale (`1600x1000` logical) + `xwayland-satellite` |
| Desktop Shell (`dux-shell`) | Working | Material 3 dynamic theming (`matugen`), Spotlight, lock screen, notifications, OSD |
| Login Greeter (`greetd`) | Working | `greetd-tuigreet` launching `niri-session` with `pam_gnome_keyring.so` unlock |
| Wi-Fi (`BCM4377b` `fiji`) | Working | Self-healing firmware + `brcmfmac` `feature_disable=0x82000` + NetworkManager `iwd` |
| Bluetooth (`BRCM4377`) | Working | `hci_bcm4377` + `bluez` service enablement |
| Audio (Apple T2) | Working | Dual `apple_bce` / `t2bce` detection + PipeWire `48 kHz` quantum `1024` + `apple-t2-audio-config` |
| Keyboard & Backlight | Working | `Command (⌘)` as Niri `Mod`, `hid_apple` `fnmode=1` media row, `brightnessctl` bindings |
| Force Touch Trackpad | Working | `libinput` tap-to-click, natural scroll, disable-while-typing, clickfinger |
| Graphics (Iris Plus G7) | Working | `i915` `enable_guc=3` GuC/HuC firmware offload + Wayland `environment.d` HiDPI |
| Thermal & Power Profiles | Working | `mbpfan` (`APP0001:00`, `t2fanrd` guard), `thermald` RAPL-only, `tlp` + `tlp-pd` D-Bus |
| NVMe BTRFS & Vault | Working | Automatic `/etc/fstab` `noatime,compress=zstd:1,discard=async` + optional Argon2id LUKS2 vault |
| Suspend / Lid Close | Working | `dms` lock on lid close + `logind` deep sleep + dual `apple_bce`/`t2bce` resume service |
| FaceTime HD Webcam | Partial | Kernel staging support varies by release |
| Thunderbolt 3 | Limited | USB-C PD charging, USB data, and DisplayPort Alt Mode work |
| Touch ID | Unsupported | T2 Secure Enclave has no Linux driver |

---

## Ecosystem comparison

How `iceunit` compares to alternative ways of running Linux on `MacBookAir9,1`
(detailed notes in [`docs/COMPARISON.md`](docs/COMPARISON.md)):

| Capability | `iceunit` (CachyOS + Niri + Dux Shell) | Stock CachyOS Desktop ISO | Manual Arch + `t2linux` Wiki |
| :--- | :--- | :--- | :--- |
| Unattended TTY-to-desktop command | Yes (`bash install.sh`) | Partial (GUI ISO lacks T2 Wi-Fi quirks) | No (dozens of manual wiki steps) |
| Thermal protection before heavy builds | Yes (`01-thermal-setup.sh` runs 2nd) | No (`mbpfan` unconfigured by default) | Manual |
| Dual `apple_bce` + `t2bce` kernel support | Yes | Depends on kernel snapshot | Manual service edits |
| Broadcom `0x82000` + `iwd` 5 GHz drop fix | Automatic | Defaults to `wpa_supplicant` | Manual modprobe & NM config |
| TLP + D-Bus desktop power slider (`tlp-pd`) | Automatic | Conflicts with `power-profiles-daemon` | Manual |
| Retina `1.6x` fractional Wayland config | Pre-validated KDL + Ghostty + portals | Manual display scaling | Manual |
| Unit + Docker integration test coverage | 335+ BATS + Go unit/fuzz + Arch Docker | N/A | N/A |

---

## Benchmarks

Measured engineering characteristics across the installer and shell pipeline
(methodology and reproduction steps in [`docs/BENCHMARKS.md`](docs/BENCHMARKS.md)):

| Metric | Unbatched / Baseline | `iceunit` `v0.0.3` | Improvement |
| :--- | :--- | :--- | :--- |
| Installed-package verification (`pacman -Qq`) | ~45 process forks per audit | 1 fork + Bash associative array | ~45x fewer subprocesses |
| Desktop base package transaction (`05-desktop-base.sh`) | 7 separate `pacman -S` transactions | 1 batched `pacman -S --needed` call | Single hook/initramfs pass |
| Mirror ranking (`reflector`) on re-runs | 15-40 s network probe every run | 0 ms when `/etc/pacman.d/mirrorlist` < 24 h | Instant idempotent re-run |
| Go TUI log capture memory (`ringLog`) | Unbounded `O(N)` line growth | Fixed 100-line ring buffer (`O(1)`) | Constant memory ceiling |
| Idle desktop RAM after cold boot | ~1.4-1.8 GB (GNOME + GDM) | ~480-650 MB (`greetd` + Niri + `dux-shell`) | > 60% lower idle RAM on 8/16 GB Air |

---

## Features

- **Thermal-First Execution Order**: `installer/main.go` schedules
  `01-thermal-setup.sh` immediately after core package sync so the fanless-heatsink
  `MacBookAir9,1` chassis is actively cooled by `mbpfan` (`55 C` low / `66 C`
  high / `80 C` max) and RAPL-capped by `thermald` during the rest of setup.
- **Three-Tier Self-Healing Wi-Fi**: `02-wifi-firmware.sh` supports pre-install
  macOS EFI caching (`macos-cache`), Live USB activation (`live-iso`), and
  unattended recovery from local backup, EFI cache, or SHA-256 verified
  `arch-mact2` firmware, paired with `brcmfmac` `feature_disable=0x82000` and
  `iwd`.
- **Scrollable-Tiling Retina Desktop**: `05-desktop-base.sh` and
  `10-niri-setup.sh` configure `greetd-tuigreet`, `niri`, `dux-shell` (`dms`),
  `xwayland-satellite`, `1.6x` Retina scaling on `eDP-1`, Force Touch trackpad
  gestures, `Command (⌘)` modifier bindings, and native Wayland HiDPI flags.
- **Zero-Conflict Power & Sleep**: pairs `tlp` (`USB_AUTOSUSPEND=0` to keep the
  T2 VHCI keyboard/trackpad alive, `PCIE_ASPM_ON_BAT=powersupersave`) with
  `tlp-pd` for Dux Shell power profile switching and a dual `apple_bce`/`t2bce`
  systemd suspend/resume hook.
- **Optional Argon2id LUKS2 Code Vault**: `00-setup-vault.sh`,
  `05-mount-vault.sh`, and `06-unmount-vault.sh` manage an encrypted BTRFS
  loopback vault (`~/.vault.img` mounted at `~/Code`) with detached LUKS header
  backups.
- **40+ Point Health Verifier & Auto-Fix**: `99-verify-install.sh` checks every
  kernel parameter, T2 module, sysctl, service, firmware file, and desktop file,
  and repairs drift automatically with `--auto-fix`.

---

## Configuration

### CLI Flags (`iceunit` and `install.sh`)

| Flag | Description |
| :--- | :--- |
| `--minimal` | Run only the 7 core T2 hardware + Niri + Dux Shell + `greetd` modules |
| `--dry-run` | Preview all commands and config writes without mutating the machine |
| `--yes` | Non-interactive mode accepting safe defaults (enabled automatically by `install.sh`) |
| `--completions <bash\|zsh\|fish>` | Emit shell completion script generated from the live flag table (`iceunit` binary) |
| `--manpage` | Emit troff `iceunit(1)` manual page to stdout (`iceunit` binary) |
| `-V`, `--version` | Print `iceunit` version and exit |
| `-h`, `--help` | Print usage summary and exit |

### Environment Variables

| Variable | Default | Effect |
| :--- | :--- | :--- |
| `ICEUNIT_PROFILE` | `full` | Set to `minimal` to match `--minimal` |
| `SKIP_T2_CHECK` | `0` | Set to `1` to bypass the `apple_bce` / `t2bce` `lsmod` preflight (containers/CI) |
| `DRY_RUN` | unset | Set `DRY_RUN=1` with `make` targets to forward `--dry-run` |
| `DOTFILES_REPO_URL` | `https://github.com/sebastienrousseau/dotfiles.git` | Target repository for `bootstrap-dotfiles.sh` |

---

## Examples

### Preview Full Provisioning Without Touching the System

```bash
bash install.sh --dry-run
```

### Run Individual Hardware or Workstation Modules via `make`

```bash
make thermal DRY_RUN=1   # Preview mbpfan + thermald setup
make wifi                # Interactive BCM4377b firmware manager
make optimise            # Apply Ice Lake kernel cmdline, TLP, PipeWire, and BTRFS fstab tuning
make niri                # Deploy Retina 1.6x Niri + Dux Shell + Ghostty configs
```

### Audit and Auto-Heal an Existing Installation

```bash
make verify              # Read-only 40+ check scorecard
make auto-fix            # Re-run only the modules needed to fix failing checks
```

### Create, Unlock, and Lock the Optional LUKS2 `~/Code` Vault

```bash
make vault               # Interactive first-time LUKS2 + BTRFS vault creation
make mount               # Unlock ~/.vault.img and mount at ~/Code
make unmount             # Flush, unmount ~/Code, and close LUKS2 mapper
```

---

## When not to use iceunit

- **Apple Silicon Macs (`M1` / `M2` / `M3` / `M4`)**: Apple Silicon uses
  ARM64 Asahi Linux drivers, not Intel Ice Lake + Apple T2 `apple_bce`/`t2bce`
  or `BCM4377b` PCIe firmware.
- **Non-Apple x86 Laptops**: `mbpfan` `APP0001:00` paths, `hid_apple`
  `fnmode=1`, `2560x1600` `1.6x` `eDP-1` scaling, and T2 VHCI suspend services
  are hardware-specific to `MacBookAir9,1`.
- **Non-Arch Distributions (Debian, Fedora, NixOS as Target Host)**: while
  `iceunit` ships `.deb`, `.rpm`, Homebrew, and Nix packages for inspecting,
  testing, and running CLI utilities, the provisioning modules invoke `pacman`,
  `limine`, and Arch systemd unit names targeting CachyOS.

---

## Development

Run the complete local verification suite with one command (details in
[`DEVELOPMENT.md`](DEVELOPMENT.md)):

```bash
make check
```

Individual targets:

```bash
make build               # Build static binary, troff manpage, and bash/zsh/fish completions
make lint                # ShellCheck 0.12+, gofmt, go vet, README, plan, markdown, and link checks
make test                # Run 335+ BATS unit tests
make test-go             # Run Go TUI unit tests
make coverage            # Enforce >= 85% statement coverage on installer/
make fuzz                # Replay Go fuzz corpus from fuzz/*.txt (set FUZZTIME=30s to mutate)
make install-smoke       # Test GNUmakefile DESTDIR FHS install and uninstall contract
make repro-check         # Verify byte-for-byte reproducible static Go binary builds
make test-docker         # Run BATS unit suite inside Arch Linux Docker container
make test-integration    # Run privileged Arch Linux integration suite
```

---

## Security

- **Vulnerability Reporting**: never open a public issue for security defects.
  Use [GitHub Private Vulnerability Reporting](https://github.com/sebastienrousseau/iceunit/security/advisories/new)
  or email `sebastienrousseau@users.noreply.github.com` (48-hour acknowledgement
  SLA; see [`SECURITY.md`](SECURITY.md)).
- **Signed Commits & Tags**: all commits and tags are signed with SSH keys listed
  in [`KEYS.asc`](KEYS.asc) (`git -c gpg.ssh.allowedSignersFile=KEYS.asc tag -v v0.0.3`).
- **Release Provenance**: every release ships `SHA256SUMS`, keyless Sigstore
  (`cosign`) bundles, GitHub SLSA build provenance attestations, and a CycloneDX
  1.5 JSON SBOM (`make sbom`); verification instructions live in
  [`pkg/VERIFY.md`](pkg/VERIFY.md).
- **Dependency Governance**: all GitHub Actions are pinned to full 40-character
  commit SHAs and audited in [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md).

---

## Documentation

| Document | Contents |
| :--- | :--- |
| <https://iceunit.com/> | Hosted user manual and step-by-step hardware guides |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | System architecture, data flow, and execution lifecycle diagrams |
| [`docs/POLICIES.md`](docs/POLICIES.md) | `0.0.1` release versioning, toolchain policy, and config backup rules |
| [`docs/MIGRATION.md`](docs/MIGRATION.md) | Upgrading from GNOME (`<= v0.0.2`) or manual `t2linux` setups |
| [`docs/COMPARISON.md`](docs/COMPARISON.md) | Feature and ergonomic comparison against alternative T2 Linux paths |
| [`docs/BENCHMARKS.md`](docs/BENCHMARKS.md) | Subprocess batching, memory, and cold-boot resource measurements |
| [`docs/packaging.md`](docs/packaging.md) | `GNUmakefile` FHS layout and AUR, Homebrew, deb, rpm, and Nix recipes |
| [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md) | Complete runtime, dev, and SHA-pinned CI dependency inventory |
| [`docs/IMPLEMENTATION-PLAN.md`](docs/IMPLEMENTATION-PLAN.md) | Current architectural audit, roadmap, decisions, and risk register |
| [`docs/adr/`](docs/adr/) | Architectural Decision Records (Niri + Dux Shell, T2 bridge + `iwd`) |

---

## Stability guarantees

- **Versioning (`0.0.1` Increments)**: releases increment by `0.0.1`
  (`v0.0.2` -> `v0.0.3` -> `v0.0.4`), reaching `v0.1.0` only after `v0.0.999`
  ([`docs/POLICIES.md`](docs/POLICIES.md)).
- **Idempotence & Backups**: every provisioning script is safe to re-run;
  pre-existing non-Iceunit configuration files (`/etc/fstab`, `/etc/mbpfan.conf`,
  `~/.config/niri/config.kdl`) are backed up with `.bak` suffixes before update.
- **CLI & Exit-Code Stability**: `--minimal`, `--dry-run`, `--yes`, `--version`,
  `--help`, `--manpage`, `--completions`, and `GNUmakefile` FHS variables
  (`PREFIX`, `DESTDIR`, `BINDIR`, `MANDIR`) remain backwards-compatible across
  `v0.0.x` releases unless accompanied by a migration entry in
  [`docs/MIGRATION.md`](docs/MIGRATION.md).

---

## License

Licensed under either of

- [Apache License, Version 2.0](LICENSE-APACHE) (`Apache-2.0`)
- [MIT License](LICENSE-MIT) (`MIT`)

at your option. Unless you explicitly state otherwise, any contribution
intentionally submitted for inclusion in `iceunit` by you, as defined in the
Apache-2.0 license, shall be dual-licensed as above, without any additional
terms or conditions.
