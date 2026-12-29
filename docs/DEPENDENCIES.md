<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Dependencies

`iceunit` keeps its dependency baseline intentionally minimal. Shell provisioning
modules use POSIX/Bash core utilities, the Go TUI installer (`installer/go.mod`)
uses only the Charmbracelet terminal UI libraries, and `package.json` is marked
`"private": true` for local VitePress documentation previews only. Every new
runtime, build, test, or CI dependency requires explicit owner approval recorded
here (`~/Code/AGENTS.md` section 11).

## Inventory

| Dependency | Kind | Pin | Where |
| :--- | :--- | :--- | :--- |
| `github.com/charmbracelet/bubbles` | Go runtime (TUI) | `v1.0.0` | `installer/go.mod`, `installer/go.sum` |
| `github.com/charmbracelet/bubbletea` | Go runtime (TUI) | `v1.3.10` | `installer/go.mod`, `installer/go.sum` |
| `github.com/charmbracelet/lipgloss` | Go runtime (TUI) | `v1.1.0` | `installer/go.mod`, `installer/go.sum` |
| `golang.org/x/sys` | Go indirect | `v0.44.0` | `installer/go.mod`, `installer/go.sum` |
| `vitepress` | Docs dev-only (`private: true`) | `1.6.3` (`vite ^6.4.6`) | `package.json`, `package-lock.json` |
| `feed` | Docs dev-only (`private: true`) | `^4.2.2` | `package.json`, `package-lock.json` |
| `gitleaks` | CI secret scanner binary | `8.30.1` (SHA-256 verified) | `.github/workflows/tests.yml` |
| `actions/checkout` | GitHub Action | `3d3c42e5aac5ba805825da76410c181273ba90b1` (v7.0.1) | `.github/workflows/*.yml` |
| `actions/setup-go` | GitHub Action | `b7ad1dad31e06c5925ef5d2fc7ad053ef454303e` (v7.0.0) | `.github/workflows/*.yml` |
| `actions/upload-artifact` | GitHub Action | `cf430e030ddbb5b0abf93d22962f4752f3646cd9` (v7.0.2) | `.github/workflows/tests.yml`, `release.yml` |
| `actions/attest-build-provenance` | GitHub Action | `4d101475d8b20a2381f78447822ac1eab6504dd8` (v4.2.2) | `.github/workflows/release.yml` |
| `actions/dependency-review-action` | GitHub Action | `a1d282b36b6f3519aa1f3fc636f609c47dddb294` (v5.0.0) | `.github/workflows/dependency-review.yml` |
| `ossf/scorecard-action` | GitHub Action | `23f22cd43608bae7a1f1fa2603d7314dee9538a5` (v2.6.0) | `.github/workflows/scorecard.yml` |
| `github/codeql-action/upload-sarif` | GitHub Action | `915412ff23e8b7659517e607487dbeae018f2934` (v4.39.5) | `.github/workflows/scorecard.yml` |
| `sigstore/cosign-installer` | GitHub Action | `756fe2d284c7292c4e9b62c8a28f1e5629c59532` (v4.1.3) | `.github/workflows/release.yml` |

## Removals (Baseline Reduction)

- Removed unpinned `ludeeus/action-shellcheck@2.0.0` in favour of native
  `shellcheck` on the runner.
- Removed unpinned `gitleaks/gitleaks-action@v2` in favour of SHA-256 verified
  `gitleaks` `8.30.1`.

## Approvals

### 2026-12-29: Standards Supply-Chain & Release Actions

- **Approved:** `actions/upload-artifact` (`cf430e030ddbb5b0abf93d22962f4752f3646cd9`, v7.0.2),
  `actions/attest-build-provenance` (`4d101475d8b20a2381f78447822ac1eab6504dd8`, v4.2.2),
  `actions/dependency-review-action` (`a1d282b36b6f3519aa1f3fc636f609c47dddb294`, v5.0.0),
  `ossf/scorecard-action` (`23f22cd43608bae7a1f1fa2603d7314dee9538a5`, v2.6.0),
  `github/codeql-action/upload-sarif` (`915412ff23e8b7659517e607487dbeae018f2934`, v4.39.5),
  and `sigstore/cosign-installer` (`756fe2d284c7292c4e9b62c8a28f1e5629c59532`, v4.1.3).
- **By:** the owner, Sebastien Rousseau, on 2026-12-29.
- **Why:** achieve full L3 `sebastienrousseau/standards` compliance (OpenSSF
  Scorecard, SLSA build provenance, keyless Sigstore release signing, and pull
  request dependency review) using the exact SHA pins vetted across `standards`,
  `passmcp`, and `code-portfolio-compliance`, while adding zero runtime, Go, or
  npm dependencies and removing two third-party wrapper actions.
