<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Development Guide

Everything required to build, lint, test, fuzz, package, and verify `iceunit`
from a clean checkout on Linux or macOS.

## Prerequisites

| Tool | Minimum Version | Purpose |
| :--- | :--- | :--- |
| `bash` | 5.1+ | Hardware and workstation provisioning scripts |
| `go` | 1.25.0+ | Static Bubble Tea TUI installer (`installer/`) |
| `shellcheck` | 0.10.0+ (0.12.0 recommended) | Static shell analysis including `SC2337` `pipefail` checks |
| `bats` (`bats-core`) | 1.11.0+ | 335+ isolated unit tests with mock system commands |
| `python3` | 3.11+ | Zero-dependency compliance, README, plan, markdown, and link checks |
| `make` (GNU Make) | 4.3+ | `GNUmakefile` FHS install contract and `Makefile` dev targets |
| `node` / `npm` | 20+ (optional) | Local VitePress documentation preview (`docs/`) |
| `docker` | 24+ (optional) | Arch Linux container unit and integration tests |

Inside VS Code or GitHub Codespaces, open `.devcontainer/devcontainer.json` to
get every prerequisite pre-installed automatically.

## Single Validation Gate

Run the full local verification gate before committing or opening a pull
request:

```bash
make check
```

`make check` runs:

1. **ShellCheck** across `install.sh`, `bootstrap-dotfiles.sh`, `scripts/*.sh`,
   `workstation/*.sh`, and `mise-plugins/*/bin/*`
2. **Go formatting and static analysis** (`gofmt -l`, `go vet ./...`)
3. **Go unit tests, fuzz seed corpus replay, and >= 85% coverage gate**
4. **CLI asset generation and FHS install contract** (`GNUmakefile` staged into
    a temporary `DESTDIR`, checking binary, manpage, and completions)
5. **BATS unit test suite** (`tests/*.bats`, 335+ assertions)
6. **Repository compliance checks** (`README-TEMPLATE.md`, `IMPLEMENTATION-PLAN.md`,
   markdown lint, internal link integrity, and release highlights check)

## Common Commands

```bash
make build              # Build static dist/iceunit binary + manpage + completions
make lint               # ShellCheck + gofmt + go vet + markdown/README/plan/link checks
make test               # Run BATS unit test suite
make test-go            # Run Go installer unit tests with race detector
make coverage           # Enforce >= 85% statement coverage on installer/
make fuzz               # Replay Go fuzz corpus (set FUZZTIME=10s for active fuzzing)
make install-smoke      # Stage `make DESTDIR=... install` and verify FHS tree
make repro-check        # Build static binary twice and verify identical SHA-256
make docs-build         # Build local VitePress site (requires npm ci)
make test-docker        # Run BATS suite inside Arch Linux container
make test-integration   # Run privileged Arch Linux integration suite
```

## Architecture & Script Rules

1. **Strict mode**: every shell script starts with `#!/usr/bin/env bash` and
   `set -Eeuo pipefail`.
2. **No `cmd | grep -q` under `pipefail`**: always use `<<<` herestrings or
   `< <(cmd)` process substitution so fast-exiting `grep -q` never causes
   `SIGPIPE` races (`SC2337`).
3. **Root guards**: system-mutating functions call `require_root()` rather than
   inline `[[ $EUID -ne 0 ]]` so BATS `prepare_script()` can mock root safely.
4. **SUDO_USER resolution**: always resolve the target desktop user and home
   directory via `getent passwd "$SUDO_USER"` rather than `$HOME`, because
   `install.sh` elevates via `sudo`.
5. **Complexity budgets**: functions stay at or below 60 lines (cyclomatic <= 10,
   cognitive <= 15), files stay under 500 lines, and new linter suppressions are
   prohibited.
6. **Zero unapproved dependencies**: do not add Go modules, npm packages, or
   GitHub Actions without explicit owner approval recorded in
   [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md).

## Release Workflow

1. Create branch `feat/v<next-version>` from `main` (versions increment by
   `0.0.1`: `v0.0.2` -> `v0.0.3` -> `v0.0.4`).
2. Update `CHANGELOG.md`, `docs/changelog.md`, `CITATION.cff`, `package.json`,
   `installer/version.go`, and write `docs/releases/v<next-version>.md`.
3. Run `make check` and `make repro-check`.
4. Commit with SSH signature and sign-off (`git commit -s`).
5. After merging to `main`, create a signed annotated tag
   (`git tag -s v<next-version> -m "iceunit <next-version>"`) and push the tag
   to trigger `.github/workflows/release.yml`.
