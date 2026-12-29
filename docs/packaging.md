<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Packaging Guide

`iceunit` conforms to the standard Unix `GNUmakefile` install contract so
downstream packagers across Arch Linux / CachyOS (AUR), Debian/Ubuntu, Fedora,
Homebrew, and NixOS can stage reproducible FHS trees with zero network access
during `install`.

## FHS Installation Layout (`GNUmakefile`)

```bash
make -f GNUmakefile all VERSION=0.0.3
make -f GNUmakefile DESTDIR=/tmp/stage PREFIX=/usr install
```

| Path under `$(DESTDIR)$(PREFIX)` | Contents |
| :--- | :--- |
| `bin/iceunit` | Static `CGO_ENABLED=0` Go TUI orchestrator binary |
| `lib/iceunit/scripts/*.sh` | Core T2 hardware, Wi-Fi, thermal, optimiser, vault, and audit scripts |
| `lib/iceunit/workstation/*.sh` | Niri, Dux Shell, greetd, AI/DevOps, security, dotfiles, and mise scripts |
| `lib/iceunit/mise-plugins/` | Built-in `mise` plugin definitions (`ollama`, `claude-code`, `droid-factory`) |
| `share/man/man1/iceunit.1` | Troff manual page generated directly from `iceunit --manpage` |
| `share/bash-completion/completions/iceunit` | Bash completion generated from `iceunit --completions bash` |
| `share/zsh/site-functions/_iceunit` | Zsh completion generated from `iceunit --completions zsh` |
| `share/fish/vendor_completions.d/iceunit.fish` | Fish completion generated from `iceunit --completions fish` |
| `share/doc/iceunit/` | `README.md`, `CHANGELOG.md`, `LICENSE`, `LICENSE-APACHE`, `LICENSE-MIT` |

Note on `resolveProjectRoot`: when `iceunit` is installed at
`$(PREFIX)/bin/iceunit`, it automatically checks `$(PREFIX)/lib/iceunit` first
and falls back to the repository parent directory during local source checkouts.

## Distribution Recipes (`pkg/`)

| Ecosystem | Recipe Path | Target |
| :--- | :--- | :--- |
| Arch Linux / CachyOS (AUR) | [`pkg/aur/PKGBUILD`](https://github.com/sebastienrousseau/iceunit/blob/main/pkg/aur/PKGBUILD), [`pkg/aur/.SRCINFO`](https://github.com/sebastienrousseau/iceunit/blob/main/pkg/aur/.SRCINFO) | Primary target OS (`makepkg -si`) |
| Homebrew (macOS / Linux) | [`pkg/brew/iceunit.rb`](https://github.com/sebastienrousseau/iceunit/blob/main/pkg/brew/iceunit.rb) | Pre-flight firmware caching & CLI audit on macOS |
| Debian / Ubuntu | [`pkg/deb/control`](https://github.com/sebastienrousseau/iceunit/blob/main/pkg/deb/control) | `.deb` staging via `dpkg-deb --root-owner-group` |
| Fedora / RHEL | [`pkg/rpm/iceunit.spec`](https://github.com/sebastienrousseau/iceunit/blob/main/pkg/rpm/iceunit.spec) | `.rpm` staging via `rpmbuild -bb` |
| Nix / NixOS | [`pkg/nix/package.nix`](https://github.com/sebastienrousseau/iceunit/blob/main/pkg/nix/package.nix) | Reproducible `buildGoModule` derivation |

## Repology & Upstream Tracking

Distribution package availability across repositories is tracked via Repology
under project name `iceunit` (`https://repology.org/project/iceunit/versions`).
Because `iceunit` is a local hardware provisioning CLI rather than a network
daemon, it ships static binary tarballs and native OS package recipes rather
than a runtime container image.

## Reproducible Builds

Static Go builds use:

```bash
CGO_ENABLED=0 go -C installer build -trimpath -buildvcs=false \
  -ldflags="-s -w -buildid= -X main.version=${VERSION}" \
  -o dist/iceunit .
```

`make repro-check` (and CI) builds the binary twice into separate directories
and verifies byte-for-byte SHA-256 equality. Release provenance and signature
verification steps are documented in [`pkg/VERIFY.md`](https://github.com/sebastienrousseau/iceunit/blob/main/pkg/VERIFY.md).
