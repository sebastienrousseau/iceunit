<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Verifying iceunit Releases

Every `iceunit` release carries four independent verification layers: SSH-signed
git tags, `SHA256SUMS`, keyless Sigstore (`cosign`) signatures, and GitHub SLSA
build provenance attestations.

## 1. Verify the Signed Git Tag (`KEYS.asc`)

```bash
git clone https://github.com/sebastienrousseau/iceunit.git
cd iceunit
git -c gpg.ssh.allowedSignersFile=KEYS.asc tag -v v0.0.4
```

Cross-check the key fingerprint against GitHub's public signing-key API:

```bash
curl -fsSL https://api.github.com/users/sebastienrousseau/ssh_signing_keys
```

## 2. Verify Archive SHA-256 Checksums

Download the release archive and `SHA256SUMS` from
<https://github.com/sebastienrousseau/iceunit/releases>:

```bash
sha256sum --check --ignore-missing SHA256SUMS
```

## 3. Verify SLSA Build Provenance

Verify that the archive was built cleanly on GitHub Actions from
`sebastienrousseau/iceunit`:

```bash
gh attestation verify iceunit-0.0.4-linux-amd64.tar.gz --owner sebastienrousseau
```

Offline verification using the attached `.intoto.jsonl` bundle:

```bash
gh attestation verify iceunit-0.0.4-linux-amd64.tar.gz \
  --owner sebastienrousseau \
  --bundle SHA256SUMS.intoto.jsonl
```

## 4. Verify Keyless Sigstore Signature (`cosign`)

```bash
cosign verify-blob SHA256SUMS \
  --bundle SHA256SUMS.sigstore.json \
  --certificate-identity-regexp 'https://github\.com/sebastienrousseau/iceunit/\.github/workflows/release\.yml@refs/tags/v.*' \
  --certificate-oidc-issuer 'https://token.actions.githubusercontent.com'
```

## 5. Inspect the CycloneDX SBOM

Every release attaches `iceunit-<version>.cdx.json` listing all Go modules and
pinned versions compiled into the static `iceunit` binary.
