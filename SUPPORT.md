<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Support

Where to find answers, diagnose hardware issues, or report bugs for `iceunit`.

| Goal | Destination |
| :--- | :--- |
| Inspect CLI options | `iceunit --help`, `bash install.sh --help`, or `man iceunit` |
| Read the manual | <https://iceunit.com/> (source in [`docs/`](docs/)) |
| Audit a MacBookAir9,1 installation | `bash scripts/99-verify-install.sh` (or `make verify`) |
| Auto-heal failed hardware checks | `sudo bash scripts/99-verify-install.sh --auto-fix` |
| Recover Broadcom Wi-Fi firmware | `bash scripts/02-wifi-firmware.sh guide` or [`docs/guide/wifi-firmware.md`](docs/guide/wifi-firmware.md) |
| Report a bug | [Open an issue](https://github.com/sebastienrousseau/iceunit/issues/new/choose) |
| Report a security vulnerability | **Do not open a public issue.** Follow [`SECURITY.md`](SECURITY.md) |
| Contribute a change | [`CONTRIBUTING.md`](CONTRIBUTING.md) and [`DEVELOPMENT.md`](DEVELOPMENT.md) |
| Package `iceunit` for a distro | [`docs/packaging.md`](docs/packaging.md) and [`pkg/`](pkg/) |
| Migrate from GNOME or stock t2linux | [`docs/MIGRATION.md`](docs/MIGRATION.md) |

## Before Opening an Issue

Run the non-destructive health audit and include its output (plus kernel
version):

```bash
bash scripts/99-verify-install.sh
uname -r
lsmod | grep -E 'apple_bce|t2bce|brcmfmac'
```

Never paste LUKS2 passphrases, private SSH keys, or personal Wi-Fi credentials.

## Supported Hardware and Scope

`iceunit` is purpose-built and tested on the **2020 Intel MacBook Air
(`MacBookAir9,1`, Apple T2 security chip, Ice Lake i3/i5/i7, Broadcom
BCM4377b)** running **CachyOS** with **Niri** and **Dux Shell (`dux-shell`)**.
Other T2 MacBook models share many `apple_bce` / `t2bce` traits, but fan curves,
Retina scaling (`1.6x` on `2560x1600`), and Broadcom NVRAM IDs (`bali`) are
calibrated specifically for `MacBookAir9,1`.

## Response Expectations

| Category | Expectation |
| :--- | :--- |
| Security vulnerability | Initial acknowledgement within 48 hours per [`SECURITY.md`](SECURITY.md) |
| Reproducible hardware defect | Triaged best-effort by a single maintainer |
| Feature request | Reviewed against [`docs/IMPLEMENTATION-PLAN.md`](docs/IMPLEMENTATION-PLAN.md) |

There is no paid support and no commercial SLA.
