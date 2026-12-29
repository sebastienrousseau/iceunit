<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# iceunit - Plan

## 1. Status

| Field | Value |
| :--- | :--- |
| As of | 2026-12-29 |
| Release target | `v0.0.3` on branch `feat/v0.0.3` ([PR #11](https://github.com/sebastienrousseau/iceunit/pull/11)) |
| Compliance target | Tier `L3`, Criticality `standard` (`.compliance.yml`) |
| Owner | Sebastien Rousseau (`@sebastienrousseau`) |
| Verification gate | `make check` (ShellCheck 0.12.0, Go vet/fmt/coverage/fuzz, 335 BATS tests, FHS smoke, reproducibility, compliance checks) |

`iceunit` `v0.0.3` completes the architectural migration from GNOME/GDM to Niri +
Dux Shell (`dux-shell`) on the 2020 Intel T2 MacBook Air (`MacBookAir9,1`) and
brings the repository into full L3 alignment with
`sebastienrousseau/standards`.

## 2. Decisions

### Open

| ID | Question | Options | Lean | Needed By |
| :--- | :--- | :--- | :--- | :--- |
| O1 | Automated AUR publication hook on tag push | Manual AUR push from release asset vs dedicated CI AUR SSH secret | Manual AUR sync after verifying GitHub Release SLSA attestation | `v0.0.4` |

### Made

| ID | Decision | Rationale | Record |
| :--- | :--- | :--- | :--- |
| D1 | Replace GNOME + GDM completely with Niri + `dux-shell` + `greetd-tuigreet` | Cuts idle RAM by ~1 GB on 8/16 GB LPDDR4X, eliminates extension rot, and requires zero AUR login packages | [`docs/adr/0001-niri-and-dux-shell-wayland-stack.md`](adr/0001-niri-and-dux-shell-wayland-stack.md) |
| D2 | Support dual `apple_bce`/`t2bce`, `brcmfmac` `0x82000` + `iwd`, and `tlp` + `tlp-pd` | Prevents CachyOS modular kernel breakage, 5 GHz Wi-Fi drops, and T2 VHCI USB autosuspend lockups | [`docs/adr/0002-dual-t2-bridge-and-iwd-wifi-hardening.md`](adr/0002-dual-t2-bridge-and-iwd-wifi-hardening.md) |
| D3 | Target compliance tier `L3` (`criticality: standard`) in `.compliance.yml` | Explicit owner choice on 2026-12-29 to enforce full supply-chain, packaging, fuzzing, and documentation gates | [`.compliance.yml`](https://github.com/sebastienrousseau/iceunit/blob/main/.compliance.yml) |
| D4 | Approve 6 SHA-pinned GitHub Actions from `standards`/`passmcp` and drop unpinned wrapper actions | Eliminates `ludeeus/action-shellcheck` and `gitleaks-action` while adding SLSA, Scorecard, and Sigstore | [`docs/DEPENDENCIES.md`](DEPENDENCIES.md) |
| D5 | Backfill SSH-signed `v0.0.2` baseline tag on `main` (`87ce304`) | Anchors local tag presence (`C4.L1`) and exact `v0.0.2...v0.0.3` release changelog diffs | [`CHANGELOG.md`](https://github.com/sebastienrousseau/iceunit/blob/main/CHANGELOG.md) |

## 3. Snapshot

- **Codebase**: 2 Go files + 3 Go test/fuzz files in `installer/` (`go 1.25.0`),
  11 core hardware scripts in `scripts/`, 7 workstation scripts in
  `workstation/`, 3 `mise` plugins in `mise-plugins/`, 6 stdlib Python checks in
  `tools/`, and 21 BATS suites (`335` tests) in `tests/`.
- **Packaging**: `GNUmakefile` FHS `PREFIX`/`DESTDIR` contract plus `pkg/aur/`,
  `pkg/brew/`, `pkg/deb/`, `pkg/rpm/`, and `pkg/nix/`.
- **Documentation**: Canonical 17-section `README.md`, `docs/ARCHITECTURE.md`,
  `docs/POLICIES.md`, `docs/MIGRATION.md`, `docs/COMPARISON.md`,
  `docs/BENCHMARKS.md`, `docs/packaging.md`, `docs/DEPENDENCIES.md`, 2 ADRs, and
  VitePress manual sources mirrored to `iceunit.com`.

## 4. Commercial Lens

`iceunit` is free, dual-licensed (`Apache-2.0 OR MIT`) open-source software with
no telemetry, paid tiers, or SaaS dependencies. Its value proposition is
extending the productive lifespan of 2020 Intel T2 MacBook Air hardware with a
fast, reproducible, supply-chain-verifiable Linux engineering workstation.

## 5. Scored Audit

Evaluated against the 8-category, 24-signal compliance matrix of
`sebastienrousseau/standards` (`audit_compliance.py`):

| Category | Pre-Remediation (`a6a15c6`) | Post-Remediation (`feat/v0.0.3`) | Evidence |
| :--- | :--- | :--- | :--- |
| C1 Identity & README | `0/3` (`L0`) | `3/3` (`L3`) | Canonical 17-H2 `README.md`, `tools/readme_check.py`, toolchain matrix, CLI `--help` CI |
| C2 Documentation | `1/3` (`L1`) | `3/3` (`L3`) | `docs/ARCHITECTURE.md`, `docs/adr/`, `docs/MIGRATION.md`, VitePress CI, `tools/link_check.py` |
| C3 Build & Install UX | `1/3` (`L1`) | `3/3` (`L3`) | `GNUmakefile` + `Makefile`, `--manpage` (`iceunit.1`), `--completions` (`bash`/`zsh`/`fish`) |
| C4 Releases & Binaries | `0/3` (`L0`) | `3/3` (`L3`) | Signed `v0.0.2` tag, `CHANGELOG.md`, `release.yml` static builds, Sigstore, SLSA, CycloneDX SBOM |
| C5 Packaging | `1/3` (`L1`) | `3/3` (`L3`) | `pkg/` (`aur`, `brew`, `deb`, `rpm`, `nix`), Repology tracking, `make repro-check` in CI |
| C6 CI Quality Gates | `0/3` (`L0`) | `3/3` (`L3`) | Lint + `gofmt`, OS x Go matrix, >= 85% coverage gate, `fuzz/` + Go fuzz replay (`n/a` API/powerset) |
| C7 Supply Chain | `0/3` (`L0`) | `3/3` (`L3`) | `SECURITY.md`, `dependabot.yml`, `govulncheck` + `npm audit`, SHA pins, Scorecard, `KEYS.asc` |
| C8 Community | `0/3` (`L0`) | `3/3` (`L3`) | `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, issue/PR templates, `markdownlint`, `AGENTS.md`, `CITATION.cff`, `.devcontainer/` |

## 6. Findings

1. **Resolved - ShellCheck `0.12.0` `SC2337` Races**: 7 `cmd | grep -q` pipelines
   under `set -Eeuo pipefail` risked `SIGPIPE` exit races and were refactored to
   `<<<` and `< <(cmd)`.
2. **Resolved - Root `package.json` Classification**: adding `"private": true`
   clarifies that `package.json` pins local VitePress docs tooling rather than a
   published npm library.
3. **Resolved - Unpinned Actions & Missing Release Provenance**: `.github/workflows/`
   previously used floating `@v4`/`@v5`/`@v2` tags and had no release, Scorecard,
   or dependency-review workflows; all actions are now 40-char SHA-pinned.
4. **Resolved - `installer/testdata` Cleanup Hazard**: `TestExecuteTask*`
   previously wiped `installer/testdata` via `os.RemoveAll`; isolated to
   `installer/testdata-exec` so committed test fixtures and fuzz corpora remain
   untouched.

## 7. The Plan

| Step | Scope | Done Condition | Status |
| :--- | :--- | :--- | :--- |
| P1 | Vite `6.4.6` advisory remediation (`GHSA-p4f5-76q4-ffq7`) | `npm audit` reports `0 vulnerabilities` | Done (`a6a62d3`) |
| P2 | Niri + `dux-shell` + `greetd-tuigreet` + dual `apple_bce`/`t2bce` + `iwd` migration | 328 BATS + 53 Go tests + ShellCheck `0.12.0` pass | Done (`b2cdf08`) |
| P3 | Zero-touch `install.sh`, thermal-second ordering, Wi-Fi auto-heal, minimal install guide | 335 BATS + 53 Go tests pass | Done (`a6a15c6`) |
| P4 | Full `sebastienrousseau/standards` L3 repository, packaging, docs, and CI/release compliance | All applicable signals pass in `audit_compliance.py` and `make check` exits `0` | Done (pending commit & `v0.0.2` tag sign) |
| P5 | Companion manual sync on `sebastienrousseau/iceunit.github.io` | Mirror updated Niri + Dux Shell + minimal install pages to `_posts/` | Queued post-PR #11 review |

## 8. Risks and Trade-offs

| Risk | Likelihood | Impact | Mitigation |
| :--- | :--- | :--- | :--- |
| Apple `BCM4377b` firmware mirror (`mirror.funami.tech`) unreachable during install | Low | Medium | Three-tier fallback: local backup -> macOS EFI cache (`macos-cache`) -> pinned SHA-256 mirror package |
| CachyOS kernel renames or splits T2 bridge modules further | Medium | High | Centralised dual `apple_bce` / `t2bce` detection covered by Go and BATS unit tests |
| FaceTime HD PCIe webcam staging driver instability across kernel bumps | Medium | Low | Documented transparently as `Partial` in hardware matrix; excluded from mandatory boot services |
| Users running `install.sh` under `sudo` writing configs to `/root` | Low | High | All user-facing scripts resolve target home via `getent passwd "$SUDO_USER"` and test it in BATS |

## 9. Not to Build

- **Multi-Desktop Selector (GNOME / KDE / Hyprland Matrix)**: maintaining
  multiple compositors dilutes Retina scaling, keybinding, and PAM testing;
  `iceunit` standardises exclusively on Niri + Dux Shell.
- **Custom Kernel Patch Forks**: `iceunit` consumes upstream CachyOS and
  `arch-mact2` kernels rather than maintaining out-of-tree kernel tarballs.
- **Runtime Telemetry or Background Auto-Updaters**: scripts execute explicitly
  under operator control and never phone home.

## 10. Definition of Done

1. `make check` exits `0` with zero warnings across ShellCheck `0.12.0`,
   `gofmt`, `go vet`, Go unit tests (>= 85% coverage), Go fuzz seed replay, 335+
   BATS unit tests, `GNUmakefile` `install-smoke`, `repro-check`, and all
   `tools/*_check.py` gates.
2. `audit_compliance.py` reports `readme_template: "pass"`, `plan.ok: true`, and
   `candidate_tier: "L3"` (`24/24` checks passed or valid `n/a` once `v0.0.2`
   tag is signed).
3. Every workflow in `.github/workflows/` uses 40-char SHA-pinned Actions and
   least-privilege `permissions`.
4. All commits and tags are SSH-signed, signed off (`-s`), and free of em dashes.

## 11. Method and Evidence

- Static compliance evaluated directly with
  `code-portfolio-compliance/tools/audit_compliance.py`.
- Shell safety verified with `shellcheck 0.12.0` (including `SC2337` `pipefail`
  dataflow analysis) and `335` mocked BATS assertions in `tests/*.bats`.
- Go TUI verified with `go 1.25.0` unit tests, statement coverage gating,
  `FuzzPacmanRegex` / `FuzzRingLog` / `FuzzHandleMetaFlags` corpus replay, and
  two-pass byte-identical `repro-check`.

## 12. Family Members

| Repository | Role | Relationship |
| :--- | :--- | :--- |
| [`sebastienrousseau/iceunit`](https://github.com/sebastienrousseau/iceunit) | Lead repository: Go TUI installer, hardware/workstation scripts, tests, and packages | Authoritative source of truth |
| [`sebastienrousseau/iceunit.github.io`](https://github.com/sebastienrousseau/iceunit.github.io) | Companion public documentation site (<https://iceunit.com/>) built with `ssg` on Cloudflare Workers | Mirrors user guides from `docs/` |

## 13. Sources

- `sebastienrousseau/standards` (`AGENTS.md`, `REPO-STANDARD.md`,
  `README-TEMPLATE.md`, `PR-TEMPLATE.md`, `DIAGRAM-STANDARD.md`,
  `IMPLEMENTATION-PLAN-TEMPLATE.md`)
- CachyOS Wiki & `chwd` T2 hardware profiles (<https://wiki.cachyos.org/>)
- T2 Linux Project (`MacBookAir9,1` state matrix & `BCM4377b` firmware notes,
  <https://wiki.t2linux.org/>)
- Niri Wiki (<https://github.com/YaLTeR/niri/wiki>) and Dux Shell documentation
  (<https://duxlabs.dev/>)

## 14. Plan History

| Date | Change | Author |
| :--- | :--- | :--- |
| 2026-12-29 | Initial L3 implementation plan capturing `v0.0.3` Niri + Dux Shell migration and full `standards` remediation | Sebastien Rousseau |
