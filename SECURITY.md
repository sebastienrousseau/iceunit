<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Security Policy

## Scope

`iceunit` ships a static Go TUI installer (`installer/`), privileged hardware
and workstation provisioning scripts (`scripts/`, `workstation/`), `mise`
plugins (`mise-plugins/`), and distribution packaging recipes (`pkg/`) for
CachyOS on the 2020 Intel MacBook Air (`MacBookAir9,1`).

## Supported Versions

Versions follow the `v0.0.x` series (`0.0.1` increments per release). Only the
latest release on `main` receives security fixes:

| Version | Supported |
| :--- | :--- |
| `0.0.3` (`main` / latest) | Yes |
| `<= 0.0.2` (and legacy `1.x` tags) | No |

## Reporting a Vulnerability

Do **not** open a public GitHub issue or pull request for security
vulnerabilities.

1. **Preferred**: Open a [GitHub Private Vulnerability Report](https://github.com/sebastienrousseau/iceunit/security/advisories/new) on this repository.
2. **Email fallback**: Send a report to `sebastienrousseau@users.noreply.github.com`
   with affected file paths, line numbers, reproduction steps, and impact.

### Response Timeline (SLA)

| Stage | Target |
| :--- | :--- |
| Initial acknowledgement | Within 48 hours |
| Triage and severity assessment | Within 7 calendar days |
| Coordinated fix and advisory | Within 30 days for High/Critical findings |

## Verification and Supply Chain Integrity

- **Signed git history**: Every commit and release tag is signed with an SSH
  key published in [`KEYS.asc`](KEYS.asc). Verify tags locally with
  `git -c gpg.ssh.allowedSignersFile=KEYS.asc tag -v v0.0.3`.
- **SLSA provenance & Sigstore**: Release archives carry GitHub SLSA build
  provenance attestations (`gh attestation verify <file> --owner sebastienrousseau`),
  keyless Sigstore signatures, `SHA256SUMS`, and CycloneDX SBOMs. Full commands
  are documented in [`pkg/VERIFY.md`](pkg/VERIFY.md).
- **Pinned CI**: Every GitHub Action in `.github/workflows/` is pinned to a
  40-character commit SHA and audited continuously by Dependabot, `govulncheck`,
  `npm audit`, Gitleaks, and OpenSSF Scorecard.

## Operational Security Notes

### LUKS2 Encrypted Code Vault

`scripts/00-setup-vault.sh`, `scripts/05-mount-vault.sh`, and
`scripts/06-unmount-vault.sh` manage an optional LUKS2 container (`~/.vault.img`)
using `aes-xts-plain64` (512-bit key, SHA-512, Argon2id KDF):

- Lost passphrases cannot be recovered; there is no recovery backdoor.
- Do not add `~/.vault.img` to `/etc/fstab` (prevents headless boot stalls).
- Keep an encrypted off-device backup of `~/.vault.img` and its LUKS header.

### Broadcom Wi-Fi Firmware Provenance

`scripts/02-wifi-firmware.sh` prefers firmware extracted directly from your own
macOS partition (`macos-cache` / EFI cache) or local backups. When falling back
to `install-pkg` (`mirror.funami.tech/arch-mact2`), the archive SHA-256 digest
is verified against the pinned release hash before extraction.

### Remote Dotfiles Bootstrap

`bootstrap-dotfiles.sh` clones and runs `install.sh` from `DOTFILES_REPO_URL`.
Only point `DOTFILES_REPO_URL` at a repository whose commit signatures you
control or trust.
