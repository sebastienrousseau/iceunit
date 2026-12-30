<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Changelog

All notable changes to `iceunit` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and versioning follows [`docs/POLICIES.md`](docs/POLICIES.md) (`0.0.1`
increments per release on the `v0.0.x` series).

## [0.0.4] - 2026-12-30

### Changed

- **Go TUI Dependencies (`installer/go.mod`)**: bumped `github.com/charmbracelet/bubbles` (`v1.0.0` -> `v1.0.1`), `github.com/charmbracelet/bubbletea` (`v1.3.10` -> `v1.3.11`), and `github.com/charmbracelet/lipgloss` (`v1.1.0` -> `v1.1.1`).
- **CI & Supply-Chain Action Pins (`.github/workflows/`)**: bumped 40-character SHA pins for `actions/setup-go` (`v7.0.0` -> `v7.1.0`), `actions/dependency-review-action` (`v5.0.0` -> `v5.0.1`), `github/codeql-action/upload-sarif` (`v4.39.5` -> `v4.39.7`), and `sigstore/cosign-installer` (`v4.1.3` -> `v4.1.4`).
- **Documentation Tooling (`package.json`)**: bumped dev-only `vitepress` (`1.6.3` -> `1.6.4`) and `feed` (`^4.2.2` -> `^6.0.0`).

## [0.0.3] - 2026-12-29

### Added

- **Zero-Prerequisite Unified Installer (`install.sh`, `installer/`)**: auto-elevates via `sudo`, auto-bootstraps `go` and `make` on fresh headless CachyOS TTY installs, caches the compiled binary, runs `01-thermal-setup.sh` second to protect the `i5-1030NG7` CPU, supports `--minimal`, `--version`, `--help`, `--manpage`, and `--completions`, and runs `99-verify-install.sh` upon completion.
- **Full-Lifecycle Self-Healing Wi-Fi (`scripts/02-wifi-firmware.sh`)**: added `macos-cache` (`make wifi-macos`), `live-iso` (`make wifi-live` with GPT ESP UUID auto-detection), and unattended firmware recovery (local backup, cached EFI partition, or SHA-256 verified `arch-mact2` package).
- **Niri + Dux Shell (`dux-shell`) Wayland Stack (`workstation/05-desktop-base.sh`, `workstation/10-niri-setup.sh`)**: replaced GNOME and GDM with batched installation of `niri`, `dux-shell` (`dms`), `xwayland-satellite`, Wayland portals, `matugen`, `greetd` + `greetd-tuigreet` (`pam_gnome_keyring.so` unlock), Retina `2560x1600` `1.6` output scaling, Wayland HiDPI `environment.d` defaults, and Ghostty Retina configuration.
- **Broadcom BCM4377b & Power Hardening (`scripts/02-wifi-firmware.sh`, `scripts/03-optimise.sh`)**: added `/etc/modprobe.d/brcmfmac.conf` (`feature_disable=0x82000`), NetworkManager `iwd` backend, automatic BTRFS `/etc/fstab` tuning (`noatime,compress=zstd:1,space_cache=v2,discard=async`), `tlp-pd` D-Bus power profiles, and `hid_apple` `fnmode=1`.
- **Standards & Supply-Chain Architecture**: added `GNUmakefile` FHS install contract, generated manpage (`iceunit.1`) and bash/zsh/fish completions, `pkg/` distro recipes (AUR, deb, rpm, Homebrew, Nix), Go fuzz targets with seed corpus, `KEYS.asc`, OpenSSF Scorecard, SHA-pinned CI, CycloneDX SBOMs, Sigstore signing, SLSA build provenance, ADRs, `docs/ARCHITECTURE.md`, and `docs/IMPLEMENTATION-PLAN.md`.

### Changed

- **Dual `apple_bce` / `t2bce` T2 Bridge Support**: Go installer preflight, `macbook-suspend-fix.service`, `08-maintenance.sh`, and `99-verify-install.sh` now detect both monolithic `apple_bce` and modular `t2bce_*` CachyOS drivers.
- **Kernel Cmdline (`scripts/03-optimise.sh`, `scripts/04-bootloader.sh`)**: added `intel_iommu=on iommu=pt` and removed `pcie_aspm=off` from bootloader defaults.
- **Thermal Conflict Guard (`scripts/01-thermal-setup.sh`)**: automatically disables conflicting `t2fanrd.service` when enabling `mbpfan`.
- **Wayland Application Suite (`scripts/07-install-apps.sh`)**: replaced GNOME-only screenshot utilities with `grim` and `slurp`.
- **Security Dependencies**: bumped `golang.org/x/sys` to `0.44.0` (`GO-2026-5024`) on Go `1.25.0`, and bumped `vite` to `^6.4.6` (`GHSA-p4f5-76q4-ffq7`).

### Fixed

- Resolved all 7 ShellCheck `0.12.0` `SC2337` `pipefail` + `grep -q` races across `00-setup-vault.sh`, `02-wifi-firmware.sh`, `03-optimise.sh`, `08-maintenance.sh`, and `05-desktop-base.sh`.
- Fixed fresh-install unattended `--yes` aborts in `00-setup-vault.sh` and `05-mount-vault.sh` and fixed `SUDO_USER` `/root` path bugs in `00-ai-dev-workstation.sh`, `40-dotfiles-link.sh`, and `50-mise-plugins.sh`.

## [0.0.2] - 2026-04-15

### Changed

- Batched `pacman -Qq` queries into single-fork associative-array lookups across `00-system-init.sh`, `03-optimise.sh`, and `99-verify-install.sh`.
- Added 24-hour TTL cache for `reflector` mirror ranking and replaced unbounded Go installer log builder with a fixed 100-line ring buffer and concurrent pipe scanners.

### Fixed

- Tuned `vm.swappiness` to `133` for ZRAM swap, lowered dirty writeback centisecs to `1500`, removed `autodefrag` from NVMe BTRFS recommendations, and delegated PCIe ASPM power saving to TLP (`PCIE_ASPM_ON_BAT=powersupersave`).
- Fixed missing `COPY tests/helpers/` and `COPY tests/contracts/` directives in `tests/Dockerfile.unit`.

## [1.1.0] - 2026-03-20

*Historical pre-standard tag numbering prior to adopting the `v0.0.x` portfolio release series.*

### Added

- Added `--dry-run` and `--help` flags across all scripts, 230 BATS unit tests with mock helpers, and Arch Linux Docker unit and integration test suites.

### Fixed

- Replaced glob patterns with `find` for fish shell compatibility under `sudo bash` and fixed `((PASS++))` `set -e` exit handling in `tests/integration/run-all.sh`.

## [1.0.0] - 2026-03-01

*Historical initial public release prior to adopting the `v0.0.x` portfolio release series.*

### Added

- Initial `MacBookAir9,1` hardware scripts (`00-setup-vault.sh` through `06-unmount-vault.sh`) and VitePress documentation site.
