<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Contributing to iceunit

Contributions are welcome. Read [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md),
[`GOVERNANCE.md`](GOVERNANCE.md), and [`DEVELOPMENT.md`](DEVELOPMENT.md) before
submitting a pull request.

## Branching and Pull Request Flow

1. Fork the repository and create a branch from `main` (release work uses
   `feat/v<next-version>`; targeted fixes use `fix/<topic>` or `docs/<topic>`).
2. Keep changes surgical: one logical concern per commit, zero unrelated
   reformatting, and zero unapproved dependencies ([`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md)).
3. Sign and sign off every commit (`git commit -s` with GPG or SSH signing
   enabled; maintainer keys live in [`KEYS.asc`](KEYS.asc)):
   - Subject line: <= 50 characters, Conventional Commits (`feat:`, `fix:`,
     `docs:`, `test:`, `ci:`, `refactor:`, `chore:`), imperative mood, no
     trailing period.
   - Body lines: wrapped at 72 characters explaining *why* the change exists.
4. Run the single local verification gate and confirm zero warnings or failures:

   ```bash
   make check
   ```

5. Follow [`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md)
   with a two-line bottom-line-up-front (BLUF) summary and zero em dashes.

## Script and Go Conventions

- **Shebang & strict mode**: `#!/usr/bin/env bash` and `set -Eeuo pipefail`.
- **Pipefail safety**: never pipe into `grep -q` (`SC2337`); use `<<<` or
  `< <(cmd)`.
- **Log prefixes**: use `[INFO]`, `[OK]`, `[WARN]`, `[ERROR]` with ANSI color
  escapes and no emoji in script output.
- **Flags**: every script must support `--dry-run`, `--help`, and `--yes` where
  unattended runs apply.
- **Filesystem & mounts**: use `find` instead of globs that break under
  `sudo bash` in fish, and use `findmnt` instead of `mount | grep`.
- **Root guards**: use `require_root()` so BATS unit tests can exercise
  privileged functions inside isolated temporary roots.
- **Complexity ceilings**: functions <= 60 lines (cyclomatic <= 10, cognitive
  <= 15), files <= 500 lines, zero new `# shellcheck disable` or `//nolint`
  suppressions.

## Documentation Sync

Documentation lives in `docs/` (VitePress) and canonical governance/architecture
files (`README.md`, `docs/ARCHITECTURE.md`, `docs/POLICIES.md`,
`docs/MIGRATION.md`, `docs/packaging.md`, `docs/adr/`). The public manual at
<https://iceunit.com/> is served by Cloudflare Workers from
[`sebastienrousseau/iceunit.github.io`](https://github.com/sebastienrousseau/iceunit.github.io);
user-facing guide updates should be mirrored there when published.

## Reporting Issues

Use the structured issue forms on GitHub for bug reports and feature requests.
For security vulnerabilities, follow [`SECURITY.md`](SECURITY.md) privately.
