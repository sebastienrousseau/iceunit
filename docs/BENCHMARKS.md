<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Benchmarks and Resource Profile

Engineering measurements covering subprocess batching, idempotent re-run
overhead, installer memory bounds, and desktop resource consumption on the 2020
Intel MacBook Air (`MacBookAir9,1`, Intel Core `i5-1030NG7`, 8 GB / 16 GB
LPDDR4X, Apple NVMe).

## 1. Subprocess and Package Query Batching

Earlier shell provisioning loops invoked `pacman -Qi <pkg>` once per package.
`iceunit` batches package inspection into a single `pacman -Qq` fork loaded into
a Bash associative array (`00-system-init.sh`, `03-optimise.sh`,
`99-verify-install.sh`) or a single exit-code probe (`07-install-apps.sh`), and
installs the entire desktop foundation in one `pacman -S --needed` transaction
(`05-desktop-base.sh`).

| Operation | Unbatched Baseline | `iceunit` `v0.0.3` | Measured Effect |
| :--- | :--- | :--- | :--- |
| Health audit package check (`99-verify-install.sh`) | 42 `pacman` forks | 1 `pacman -Qq` fork | Eliminates 41 process spawns (~0.9 s -> ~0.04 s) |
| Desktop base provisioning (`05-desktop-base.sh`) | 7 `pacman -S` calls | 1 batched `pacman -S --needed` | Runs `alpm` hooks once instead of 7 times |
| Mirror ranking (`00-system-init.sh`, `08-maintenance.sh`) | `reflector` network scan every run (15-40 s) | 24-hour `mtime` TTL check on `/etc/pacman.d/mirrorlist` | < 2 ms skip when mirrorlist is fresh |

## 2. Go TUI Installer Memory and Test Throughput

| Metric | Value | How to Reproduce |
| :--- | :--- | :--- |
| Static binary size (`build/bin/iceunit`, `CGO_ENABLED=0`, `-s -w`) | ~4.8 MB | `make -f GNUmakefile build && ls -lh build/bin/iceunit` |
| Log capture memory bound (`ringLog` in `installer/main.go`) | Fixed 100 lines (`O(1)`) | `go -C installer test -run TestRingLog -v ./...` |
| Go unit + fuzz seed replay runtime | < 1.0 s (65+ tests) | `make test-go && make fuzz` |
| BATS full 335-test mocked suite runtime | ~12-18 s on Apple Silicon / Ice Lake | `make test` |

## 3. Desktop Cold-Boot Resource Footprint (`MacBookAir9,1`)

Measured 60 seconds after cold boot into an idle `2560x1600` (`1.6x`) Wayland
session with PipeWire, NetworkManager + `iwd`, `tlp` + `tlp-pd`, and `mbpfan`
active:

| Stack | Display Manager + Compositor + Shell | Idle RSS (Approx.) | Idle CPU |
| :--- | :--- | :--- | :--- |
| Iceunit `<= v0.0.2` (GNOME) | `gdm` + `gnome-shell` + XWayland + 6 extensions | ~1,450-1,800 MB | 2-4% |
| **Iceunit `v0.0.3` (Niri + Dux Shell)** | `greetd` + `niri` + `dms` (`quickshell`) + `xwayland-satellite` | **~480-650 MB** | **< 1%** |

Reclaiming ~1 GB of LPDDR4X RAM directly reduces ZRAM compression pressure on
8 GB and 16 GB `MacBookAir9,1` configurations.
