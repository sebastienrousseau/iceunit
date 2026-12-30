<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Governance

This document describes how decisions are made for `iceunit` and how the
single-maintainer model is kept safe, reproducible, and auditable.

## Model

`iceunit` is a **maintainer-led** project.
[Sebastien Rousseau](https://github.com/sebastienrousseau) is the primary
maintainer and final decision-maker on scope, hardware invariants,
architecture, and releases.

A single-maintainer repository carries an inherent bus-factor risk. We mitigate
that risk deliberately through enforced automation and documented history:

- **Automation is the reviewer.** Every change must pass `make check` before
  merge: ShellCheck `0.12+` with zero warnings, `gofmt`, `go vet`, Go unit and
  fuzz corpus replay under an 85% statement coverage gate, 335+ BATS unit
  tests, Arch Linux Docker unit and integration tests, README and plan
  compliance checks, markdown and internal link checks, `GNUmakefile` FHS
  staging verification, and vulnerability audits.
- **Signed history.** All commits and release tags are signed with SSH keys
  listed in [`KEYS.asc`](KEYS.asc) and carry a Developer Certificate of Origin
  (`Signed-off-by:`).
- **Pinned supply chain.** Every GitHub Action in `.github/workflows/` is
  pinned to a full 40-character commit SHA, dependencies are locked in
  `installer/go.sum` and `package-lock.json`, and every release ships a
  CycloneDX SBOM, Sigstore keyless signatures, and SLSA build provenance.
- **Documented decisions.** Load-bearing hardware and desktop architecture
  decisions live in [`docs/adr/`](docs/adr/) and
  [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## Decision Making

- **Routine changes** (bug fixes, hardware quirks, dependency updates, docs)
  are made on release branches (`feat/v<next-version>`) and gated by CI.
- **Architectural changes** (compositor stack, kernel bridge drivers, security
  model, CLI contract) require an ADR in [`docs/adr/`](docs/adr/).
- **Breaking changes** follow [`docs/POLICIES.md`](docs/POLICIES.md) and are
  documented in [`CHANGELOG.md`](CHANGELOG.md) and
  [`docs/MIGRATION.md`](docs/MIGRATION.md).

## Contributing

Contributions are welcome. Read [`CONTRIBUTING.md`](CONTRIBUTING.md),
[`DEVELOPMENT.md`](DEVELOPMENT.md), and [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md)
before opening a pull request.

## Succession

Should the primary maintainer become unavailable, any contributor can fork and
continue `iceunit` using the ADRs, deterministic test suite, and packaging
recipes under either [`LICENSE-APACHE`](LICENSE-APACHE) or
[`LICENSE-MIT`](LICENSE-MIT) (`Apache-2.0 OR MIT`).
