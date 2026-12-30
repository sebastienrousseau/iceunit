---
description: Release history and known issues for CachyOS MacBook Air 2020 scripts and configuration.
---

# Changelog

## v0.0.4 - December 2026

### Changed

- **Go TUI Dependencies (`installer/go.mod`)**: bumped `bubbles` (`v1.0.0` -> `v1.0.1`), `bubbletea` (`v1.3.10` -> `v1.3.11`), and `lipgloss` (`v1.1.0` -> `v1.1.1`)
- **CI & Supply-Chain Action Pins (`.github/workflows/`)**: refreshed 40-character SHA pins for `actions/setup-go` (`v7.1.0`), `actions/dependency-review-action` (`v5.0.1`), `github/codeql-action/upload-sarif` (`v4.39.7`), and `sigstore/cosign-installer` (`v4.1.4`)
- **Documentation Tooling (`package.json`)**: bumped dev-only `vitepress` (`1.6.3` -> `1.6.4`) and `feed` (`^4.2.2` -> `^6.0.0`)

## v0.0.3 — December 2026

### Added

- **Zero-Prerequisite One-Command Installer (`install.sh`, `installer/main.go`)**: auto-elevates via `sudo`, auto-bootstraps `go` and `make` on fresh headless CachyOS TTY installs, caches compiled `installer_bin`, runs `01-thermal-setup.sh` immediately second to protect the CPU, adds `--minimal` (`make install-minimal`) profile for core T2 + Niri + Dux Shell only, and runs `99-verify-install.sh` automatically upon completion
- **Full-Lifecycle Self-Healing Wi-Fi (`02-wifi-firmware.sh`)**: added `macos-cache` (`make wifi-macos`), `live-iso` (`make wifi-live` with GPT ESP UUID auto-detection), and automatic firmware recovery during unattended `--yes` installs (backup -> cached EFI -> SHA-256 verified `arch-mact2` archive)
- **Niri + Dux Shell (`dux-shell`) Desktop Stack**: replaced GNOME and GDM with single-transaction batched installation of `niri`, `dux-shell` (`dms`), `xwayland-satellite`, Wayland portals (`xdg-desktop-portal-gnome`, `xdg-desktop-portal-gtk`), `matugen`, and `greetd` + `greetd-tuigreet` launching `niri-session` with automatic `pam_gnome_keyring.so` unlock (`workstation/05-desktop-base.sh`)
- **MacBookAir9,1 Niri, Wayland HiDPI & Ghostty Polish (`workstation/10-niri-setup.sh`)**: deploys `~/.config/niri/dms/outputs.kdl` (`2560x1600` Retina `eDP-1` at `1.6` scale), `~/.config/niri/config.kdl`, `~/.config/environment.d/10-iceunit-wayland.conf` (native Wayland HiDPI for Electron/Chromium/Firefox/Qt6), `~/.config/ghostty/config` (JetBrainsMono Nerd Font Retina defaults), systemd `dms.service` link, and `niri validate` check
- **Automatic BTRFS `/etc/fstab` Tuning (`03-optimise.sh`)**: backs up `/etc/fstab` to `/etc/fstab.bak` and automatically adds `noatime,compress=zstd:1,space_cache=v2,discard=async` during `--yes` installs
- **Broadcom BCM4377b Stability (`02-wifi-firmware.sh`)**: configures `/etc/modprobe.d/brcmfmac.conf` (`feature_disable=0x82000`) and `/etc/NetworkManager/conf.d/wifi_backend.conf` (`wifi.backend=iwd`) to eliminate 5 GHz drops and `wpa_supplicant` association loops
- **TLP + `tlp-pd` D-Bus Power Profiles (`00-system-init.sh`, `03-optimise.sh`)**: enables `tlp-pd` alongside `tlp` so Dux Shell Control Center switches power profiles natively over D-Bus without `power-profiles-daemon` conflicts
- **Apple Keyboard Function Row (`03-optimise.sh`)**: writes `/etc/modprobe.d/hid_apple.conf` (`fnmode=1`) so media and brightness keys work directly while holding `Fn` accesses `F1-F12`

### Changed

- **Dual `apple_bce` / `t2bce` T2 Kernel Support**: Go installer preflight (`installer/main.go`), `macbook-suspend-fix.service` (`03-optimise.sh`), periodic maintenance (`08-maintenance.sh`), and health audit (`99-verify-install.sh`) now support both legacy `apple_bce` and modular `t2bce` kernel drivers
- **Kernel Parameters (`03-optimise.sh`, `04-bootloader.sh`)**: added `intel_iommu=on iommu=pt` for T2 PCIe/DMA stability and removed lingering `pcie_aspm=off` from `04-bootloader.sh`
- **Thermal Conflict Protection (`01-thermal-setup.sh`)**: disables conflicting `t2fanrd.service` when enabling `mbpfan`
- **Wayland Application Suite (`07-install-apps.sh`)**: replaced GNOME-only `gnome-screenshot` and `extension-manager` with `grim` and `slurp`
- iceunit.com moves to Cloudflare Workers, built with ssg from `sebastienrousseau/iceunit.github.io`; this repository stops publishing to GitHub Pages (`deploy.yml` and `docs/public/CNAME` removed)
- Installer: `golang.org/x/sys` 0.41.0 → 0.44.0 (GO-2026-5024), Go 1.25; Vite pinned to `^6.4.6` (GHSA-p4f5-76q4-ffq7)

### Fixed

- `workstation/05-desktop-base.sh`: accepted `--yes` flag passed by the interactive Go installer (`install.sh`) so unattended runs complete cleanly

---

## v0.0.2 — April 2026

### Performance

- Batch `pacman -Qq` queries into a single fork with associative-array lookups (`00-system-init.sh`, `03-optimise.sh`, `99-verify-install.sh`)
- Add 24-hour TTL cache for mirror ranking — skip re-ranking when mirrorlist is fresh (`00-system-init.sh`, `08-maintenance.sh`)
- Replace unbounded `strings.Builder` with fixed-capacity ring buffer (100 lines) in Go installer
- Replace sequential `io.MultiReader` with concurrent stdout/stderr goroutines in Go installer
- Resolve `projectRoot` once at startup instead of per-task in Go installer

### Fixed

- `vm.swappiness` `10` → `133` — correct value for ZRAM (compressed-RAM swap benefits from aggressive swapping)
- `vm.dirty_writeback_centisecs` / `vm.dirty_expire_centisecs` `6000` → `1500` — better responsiveness without excessive NVMe wear
- Removed `autodefrag` from BTRFS mount recommendations — causes write amplification on NVMe with no seek benefit
- Removed `pcie_aspm=off` from kernel cmdline — blanket disable kills 10-15% battery life
- Set TLP `PCIE_ASPM_ON_BAT=powersupersave` — per-device ASPM management by TLP replaces global kernel disable
- Fixed `tests/Dockerfile.unit` — missing `COPY tests/helpers/` and `COPY tests/contracts/` directives

### Docs

- Updated all documentation to reflect changed sysctl values, kernel parameters, BTRFS options, and TLP config
- Updated test count from 230 to 303

---

## v1.1.0 — March 2026

### Added
- `--dry-run` flag on all scripts — preview actions without modifying the system
- `--help` flag on all scripts — display usage information
- 230 unit tests using bats-core with full mock framework (`tests/*.bats`)
- Docker-based unit test container (`tests/Dockerfile.unit`) on Arch Linux
- Docker-based integration test container (`tests/Dockerfile.integration`) on Arch Linux with real packages
- Consolidated CI workflow (`.github/workflows/tests.yml`) with ShellCheck, unit tests, and integration tests
- Unit tests for all 6 workstation scripts (`tests/w*.bats`)
- Expanded integration tests covering workstation dry-run and additional core scripts
- Testing section in README, CONTRIBUTING, and scripts overview docs

### Fixed
- `02-wifi-firmware.sh`: replaced glob patterns in backup/restore with `find` commands for fish shell compatibility
- `03-optimise.sh`: replaced `sudo -u "$SUDO_USER"` with direct `HOME` override to avoid hanging AUR helpers
- `05-mount-vault.sh`: added `$USER` fallback via `whoami` for environments where `$USER` is unset (e.g. Docker containers)
- `tests/integration/run-all.sh`: fixed `((PASS++))` arithmetic causing `set -e` to exit when counter is zero

---

## v1.0.0 — March 2026

Initial public release. All scripts field-tested on MacBook Air 2020 (MacBookAir9,1) running CachyOS kernel 6.19.x.

### Added
- `00-setup-vault.sh` — first-time LUKS2 encrypted vault setup with interactive size selection
- `01-thermal-setup.sh` — mbpfan installation and fan curve configuration for APP0001:00 ACPI path
- `02-wifi-firmware.sh` — BCM4377b firmware verify, backup, restore, and re-install
- `03-optimise.sh` — Ice Lake kernel params, TLP drop-in, PipeWire T2 audio config, suspend fix service
- `04-bootloader.sh` — Limine management, optional rEFInd install, EFI boot order management
- `05-mount-vault.sh` — unlock and mount LUKS2 code vault
- `06-unmount-vault.sh` — lock and unmount LUKS2 code vault
- VitePress documentation site

### Fixed
- Replaced all glob patterns (`applesmc.*`) with `find` commands for fish shell compatibility
- Removed `sudo -u` AUR helper calls (paru/yay hang when called via sudo -u inside sudo session)
- Fan sysfs path now detected dynamically via ACPI path instead of hardcoded `applesmc.768`
- mbpfan config uses `coretemp` sensors only (applesmc TC* sensors not available via expected path on 6.19.x)

### Known Issues
- Webcam support varies by kernel version — check T2 Linux roadmap
- Thunderbolt-specific features limited
