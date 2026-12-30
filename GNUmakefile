# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# GNUmakefile - Unix FHS build, manpage, completion, and install contract for iceunit.
#
#   make                       build static binary, man page (iceunit.1), and completions
#   make check                 run full quality, security, and compliance gate
#   make install               install under $(PREFIX), default /usr/local
#   make uninstall             remove everything placed by `make install`
#   make DESTDIR=/tmp/stage install
#                              stage into a packaging root (AUR, deb, rpm, brew, nix)

VERSION ?= 0.0.4
PREFIX ?= /usr/local
DESTDIR ?=
BINDIR ?= $(PREFIX)/bin
DATADIR ?= $(PREFIX)/share
MANDIR ?= $(DATADIR)/man
DOCDIR ?= $(DATADIR)/doc/iceunit
LIBEXECDIR ?= $(PREFIX)/lib/iceunit
BASHCOMPDIR ?= $(DATADIR)/bash-completion/completions
ZSHCOMPDIR ?= $(DATADIR)/zsh/site-functions
FISHCOMPDIR ?= $(DATADIR)/fish/vendor_completions.d
BUILDDIR ?= build
DISTDIR ?= dist
INSTALL ?= install
INSTALL_PROGRAM ?= $(INSTALL) -m 0755
INSTALL_DATA ?= $(INSTALL) -m 0644

GO_LDFLAGS := -s -w -buildid= -X main.version=$(VERSION)

.PHONY: all build build-bin build-man build-completions install uninstall install-smoke repro-check

all: build-bin build-man build-completions ## Build static iceunit binary, manpage, and shell completions

include Makefile

build: all ## Alias for `all`: build binary, manpage, and shell completions

build-bin: $(BUILDDIR)/bin/iceunit

$(BUILDDIR)/bin/iceunit: installer/main.go installer/cli.go installer/go.mod installer/go.sum
	@mkdir -p $(BUILDDIR)/bin
	CGO_ENABLED=0 go -C installer build -trimpath -buildvcs=false -ldflags="$(GO_LDFLAGS)" -o ../$(BUILDDIR)/bin/iceunit .

build-man: $(BUILDDIR)/man/man1/iceunit.1 ## Generate troff manpage (iceunit.1) from CLI metadata

$(BUILDDIR)/man/man1/iceunit.1: $(BUILDDIR)/bin/iceunit
	@mkdir -p $(BUILDDIR)/man/man1
	$(BUILDDIR)/bin/iceunit --manpage > $(BUILDDIR)/man/man1/iceunit.1

build-completions: $(BUILDDIR)/completions/iceunit.bash $(BUILDDIR)/completions/_iceunit $(BUILDDIR)/completions/iceunit.fish ## Generate bash, zsh, and fish completions

$(BUILDDIR)/completions/iceunit.bash $(BUILDDIR)/completions/_iceunit $(BUILDDIR)/completions/iceunit.fish: $(BUILDDIR)/bin/iceunit
	@mkdir -p $(BUILDDIR)/completions
	$(BUILDDIR)/bin/iceunit --completions bash > $(BUILDDIR)/completions/iceunit.bash
	$(BUILDDIR)/bin/iceunit --completions zsh > $(BUILDDIR)/completions/_iceunit
	$(BUILDDIR)/bin/iceunit --completions fish > $(BUILDDIR)/completions/iceunit.fish

install: all ## Install static binary, modules, manpage, completions, and docs into $(DESTDIR)$(PREFIX)
	$(INSTALL) -d "$(DESTDIR)$(BINDIR)"
	$(INSTALL_PROGRAM) "$(BUILDDIR)/bin/iceunit" "$(DESTDIR)$(BINDIR)/iceunit"
	$(INSTALL) -d "$(DESTDIR)$(LIBEXECDIR)/scripts" "$(DESTDIR)$(LIBEXECDIR)/workstation"
	$(INSTALL_PROGRAM) install.sh bootstrap-dotfiles.sh "$(DESTDIR)$(LIBEXECDIR)/"
	$(INSTALL_PROGRAM) scripts/*.sh "$(DESTDIR)$(LIBEXECDIR)/scripts/"
	$(INSTALL_PROGRAM) workstation/*.sh "$(DESTDIR)$(LIBEXECDIR)/workstation/"
	cp -R mise-plugins "$(DESTDIR)$(LIBEXECDIR)/"
	$(INSTALL) -d "$(DESTDIR)$(MANDIR)/man1"
	$(INSTALL_DATA) "$(BUILDDIR)/man/man1/iceunit.1" "$(DESTDIR)$(MANDIR)/man1/iceunit.1"
	$(INSTALL) -d "$(DESTDIR)$(BASHCOMPDIR)" "$(DESTDIR)$(ZSHCOMPDIR)" "$(DESTDIR)$(FISHCOMPDIR)"
	$(INSTALL_DATA) "$(BUILDDIR)/completions/iceunit.bash" "$(DESTDIR)$(BASHCOMPDIR)/iceunit"
	$(INSTALL_DATA) "$(BUILDDIR)/completions/_iceunit" "$(DESTDIR)$(ZSHCOMPDIR)/_iceunit"
	$(INSTALL_DATA) "$(BUILDDIR)/completions/iceunit.fish" "$(DESTDIR)$(FISHCOMPDIR)/iceunit.fish"
	$(INSTALL) -d "$(DESTDIR)$(DOCDIR)"
	$(INSTALL_DATA) LICENSE LICENSE-APACHE LICENSE-MIT README.md CHANGELOG.md "$(DESTDIR)$(DOCDIR)/"

uninstall: ## Remove files installed by `make install`
	rm -f "$(DESTDIR)$(BINDIR)/iceunit"
	rm -rf "$(DESTDIR)$(LIBEXECDIR)"
	rm -f "$(DESTDIR)$(MANDIR)/man1/iceunit.1"
	rm -f "$(DESTDIR)$(BASHCOMPDIR)/iceunit"
	rm -f "$(DESTDIR)$(ZSHCOMPDIR)/_iceunit"
	rm -f "$(DESTDIR)$(FISHCOMPDIR)/iceunit.fish"
	rm -rf "$(DESTDIR)$(DOCDIR)"

install-smoke: ## Verify DESTDIR FHS install, manpage, completions, and uninstall round-trip
	rm -rf "$(BUILDDIR)/stage"
	$(MAKE) -f GNUmakefile DESTDIR="$(PWD)/$(BUILDDIR)/stage" PREFIX=/usr VERSION="$(VERSION)" install
	test -x "$(BUILDDIR)/stage/usr/bin/iceunit"
	test -s "$(BUILDDIR)/stage/usr/share/man/man1/iceunit.1"
	test -s "$(BUILDDIR)/stage/usr/share/bash-completion/completions/iceunit"
	test -s "$(BUILDDIR)/stage/usr/share/zsh/site-functions/_iceunit"
	test -s "$(BUILDDIR)/stage/usr/share/fish/vendor_completions.d/iceunit.fish"
	test -x "$(BUILDDIR)/stage/usr/lib/iceunit/scripts/99-verify-install.sh"
	"$(BUILDDIR)/stage/usr/bin/iceunit" --version | grep -q "iceunit $(VERSION)"
	"$(BUILDDIR)/stage/usr/bin/iceunit" --help | grep -q -- "--minimal"
	$(MAKE) -f GNUmakefile DESTDIR="$(PWD)/$(BUILDDIR)/stage" PREFIX=/usr uninstall
	test ! -e "$(BUILDDIR)/stage/usr/bin/iceunit"
	rm -rf "$(BUILDDIR)/stage"

repro-check: ## Verify reproducible static Go binary builds (byte-identical SHA-256)
	@mkdir -p "$(BUILDDIR)/repro-a" "$(BUILDDIR)/repro-b"
	CGO_ENABLED=0 go -C installer build -trimpath -buildvcs=false -ldflags="$(GO_LDFLAGS)" -o "../$(BUILDDIR)/repro-a/iceunit" .
	CGO_ENABLED=0 go -C installer build -trimpath -buildvcs=false -ldflags="$(GO_LDFLAGS)" -o "../$(BUILDDIR)/repro-b/iceunit" .
	cmp -s "$(BUILDDIR)/repro-a/iceunit" "$(BUILDDIR)/repro-b/iceunit"
	@rm -rf "$(BUILDDIR)/repro-a" "$(BUILDDIR)/repro-b"
	@printf '[OK] Static binary build is byte-for-byte reproducible.\n'
