<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Policies

## Versioning

`iceunit` versions increment by `0.0.1` per release (`v0.0.2` -> `v0.0.3` ->
`v0.0.4`), advancing to `v0.1.0` only after `v0.0.999`. Legacy `v1.0.0` and
`v1.1.0` changelog entries predate adoption of the portfolio `v0.0.x` standard.
All work for a release lands on `feat/v<next-version>` and reaches `main`
through a single reviewed pull request.

## Minimum Toolchain Policy

| Toolchain / Component | Floor | Tested in CI | Floor-Raise Policy |
| :--- | :--- | :--- | :--- |
| Go (`installer/go.mod`) | `1.25.0` | `go.mod` floor + `stable` (Linux & macOS) | Documented in `CHANGELOG.md` and `docs/MIGRATION.md` |
| GNU Bash | `5.1` | Ubuntu 24.04, macOS, Arch Linux Docker | Tracks supported Arch/CachyOS and Ubuntu LTS releases |
| Linux Kernel (target host) | `6.12+` | Mocked in BATS; `6.19+` on hardware | Dual `apple_bce` and `t2bce` support retained in parallel |
| Python (repo checks) | `3.11` | Ubuntu 24.04 `python3` | Standard library only; zero PyPI dependencies |
| Node.js (local VitePress) | `20` | Ubuntu 24.04 `node` | Private dev tooling only (`"private": true`) |

## Stability and Configuration Backup Policy

1. **Idempotent Execution**: running any script or `bash install.sh` multiple
   times produces the same converged machine state without duplicate kernel
   parameters or duplicate mount options.
2. **Non-Destructive Backups**: before modifying pre-existing user or system
   files (`/etc/fstab`, `/etc/mbpfan.conf`, `~/.config/niri/config.kdl`),
   scripts write a `.bak` backup copy and preserve custom `outputs.kdl` unless
   `--force` is explicitly supplied.
3. **CLI Contract**: removal or renaming of a documented flag on `iceunit` or
   `install.sh`, or removal of a `GNUmakefile` FHS path variable, is treated as
   a breaking change requiring a migration entry in
   [`docs/MIGRATION.md`](MIGRATION.md).
