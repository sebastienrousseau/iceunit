<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# AGENTS.md - iceunit Repository Charter

Inherits and enforces [`~/Code/AGENTS.md`](https://github.com/sebastienrousseau/standards)
across every file, script, Go module, workflow, and release in `iceunit`.

## 1. Purpose and Hardware Scope

`iceunit` transforms a minimal **CachyOS** installation on the **2020 Intel
MacBook Air (`MacBookAir9,1`, Apple T2 security chip, Ice Lake CPU, Broadcom
BCM4377b)** into a deterministic **Niri + Dux Shell (`dux-shell`)** Wayland
workstation.

## 2. Single Validation Command

Run before claiming any change is complete:

```bash
make check
```

Every component in `make check` must pass with zero warnings:

- ShellCheck (`0.12.0` clean, zero `SC2337` `pipefail` races, zero new suppressions)
- `gofmt -l installer` (empty output) and `go -C installer vet ./...`
- `go -C installer test -count=1 ./...` + fuzz corpus replay + >= 85% statement coverage
- `make install-smoke` (`GNUmakefile` staged `DESTDIR` FHS tree verification)
- `bats tests/*.bats` (335+ unit tests)
- `python3 scripts/readme_check.py`, `scripts/plan_check.py`,
  `scripts/markdown_check.py`, and `scripts/link_check.py`

## 3. Non-Negotiable Repository Invariants

1. **No `cmd | grep -q` under `set -Eeuo pipefail`**: ShellCheck `0.12+` flags
   `SC2337` because `grep -q` closes the pipe early and races with `SIGPIPE`.
   Always use `grep -q ... <<< "$var"` or `grep -q ... < <(cmd)`.
2. **Root checks use `require_root()`**: never inline `[[ $EUID -ne 0 ]]` inside
   functions tested by BATS; `tests/helpers/common.bash` (`prepare_script`)
   overrides `require_root()` to test privileged paths unprivileged.
3. **Dual T2 driver support**: always check for **both** `apple_bce` (monolithic)
   and `t2bce` (`t2bce_core` / `t2bce_vhci` / `t2bce_audio`) across Go and Bash.
4. **Target user resolution under `sudo`**: `install.sh` auto-elevates via
   `sudo`. Scripts writing user configs (`~/.config/niri`, `~/.config/ghostty`,
   dotfiles, `mise`) must resolve the real user's home via
   `getent passwd "${SUDO_USER:-}"`, never bare `$HOME` (`/root`).
5. **No em dashes (`U+2014`)**: never write em-dash characters (`U+2014`) in PR
   descriptions, release highlights, `docs/IMPLEMENTATION-PLAN.md`, or new
   documentation. Use commas, colons, parentheses, or spaced hyphens (` - `).
6. **Zero unapproved dependencies**: add no Go module, npm package, runtime
   tool, container base image, or GitHub Action without explicit user approval
   recorded in [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md).
7. **Signed commits and tags**: all commits and tags are SSH-signed (Secretive
   on macOS, verified against [`KEYS.asc`](KEYS.asc)), carry `Signed-off-by:`
   (`git commit -s`), use <= 50-character imperative subjects without trailing
   periods, and wrap body lines at 72 characters.
8. **Handover commands**: any terminal command handed to the user must live in
   an executable `/tmp/iceunit/<script-name>.sh` script invoked via
   `zsh /tmp/iceunit/<script-name>.sh`.
