# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT

.PHONY: help check demo provision provision-minimal bootstrap \
       lint markdownlint readme-check plan-check link-check \
       test test-go coverage fuzz sbom test-docker test-integration \
       test-all verify docs docs-build docs-preview clean \
       init vault thermal wifi wifi-macos wifi-live optimise bootloader mount unmount apps maintenance \
       backup auto-fix \
       desktop ai-dev niri devops security dotfiles mise-plugins

SHELL := /bin/bash
FUZZTIME ?=
COVERAGE_THRESHOLD ?= 85

# Pass DRY_RUN=1 to preview script actions without modifying the system
ifdef DRY_RUN
FLAGS := --dry-run
else
FLAGS :=
endif

# ── Help ─────────────────────────────────────────────────────────────────────

help: ## Show this help
	@grep -hE '^[a-zA-Z0-9_-]+:.*##' $(MAKEFILE_LIST) | sort -u | \
		awk 'BEGIN {FS = ":.*## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

# ── Provisioning (MacBookAir9,1) ─────────────────────────────────────────────

provision: ## Run the interactive Iceunit installer - full workstation (supports DRY_RUN=1)
	bash ./install.sh $(FLAGS)

install-minimal: provision-minimal
provision-minimal: ## Install core T2 hardware fixes, Niri, Dux Shell & greetd only
	bash ./install.sh --minimal $(FLAGS)

bootstrap: ## Bootstrap dotfiles from remote repo
	./bootstrap-dotfiles.sh

# ── Scripts (run individually, supports DRY_RUN=1) ───────────────────────────

init: ## Smart package synchronisation (00-system-init.sh)
	sudo bash scripts/00-system-init.sh $(FLAGS)

vault: ## Create LUKS2 encrypted vault (00-setup-vault.sh)
	bash scripts/00-setup-vault.sh $(FLAGS)

thermal: ## Fix fan/thermal control (01-thermal-setup.sh)
	sudo bash scripts/01-thermal-setup.sh $(FLAGS)

wifi: ## Manage Wi-Fi/BT firmware (02-wifi-firmware.sh)
	bash scripts/02-wifi-firmware.sh $(FLAGS)

wifi-macos: ## Cache Broadcom Wi-Fi/BT firmware to EFI from macOS before booting USB
	bash scripts/02-wifi-firmware.sh macos-cache $(FLAGS)

wifi-live: ## Activate Broadcom Wi-Fi + iwd inside the CachyOS Live USB
	sudo bash scripts/02-wifi-firmware.sh live-iso $(FLAGS)

optimise: ## Apply system optimisations (03-optimise.sh)
	sudo bash scripts/03-optimise.sh $(FLAGS)

bootloader: ## Manage Limine & boot order (04-bootloader.sh)
	sudo bash scripts/04-bootloader.sh $(FLAGS)

mount: ## Unlock and mount code vault (05-mount-vault.sh)
	bash scripts/05-mount-vault.sh $(FLAGS)

unmount: ## Lock and unmount code vault (06-unmount-vault.sh)
	bash scripts/06-unmount-vault.sh $(FLAGS)

apps: ## Standard application suite (07-install-apps.sh)
	bash scripts/07-install-apps.sh $(FLAGS)

maintenance: ## Periodic maintenance (08-maintenance.sh)
	sudo bash scripts/08-maintenance.sh $(FLAGS)

backup: ## Back up Wi-Fi/BT firmware (02-wifi-firmware.sh backup)
	bash scripts/02-wifi-firmware.sh backup

auto-fix: ## Verify and auto-fix failed checks (99-verify-install.sh --auto-fix)
	sudo bash scripts/99-verify-install.sh --auto-fix

# ── Workstation (run individually, supports DRY_RUN=1) ───────────────────────

desktop: ## Desktop foundation - Niri, Dux Shell, greetd, fonts, timers (05-desktop-base.sh)
	sudo bash workstation/05-desktop-base.sh $(FLAGS)

ai-dev: ## AI/LLM & developer stack (00-ai-dev-workstation.sh)
	sudo bash workstation/00-ai-dev-workstation.sh $(FLAGS)

niri: ## Niri + Dux Shell configuration for MacBook Air 2020 (10-niri-setup.sh)
	bash workstation/10-niri-setup.sh $(FLAGS)

devops: ## DevOps & cloud-native tools (20-devops-tools.sh)
	sudo bash workstation/20-devops-tools.sh $(FLAGS)

security: ## Firewall & secrets hardening (30-security-tools.sh)
	sudo bash workstation/30-security-tools.sh $(FLAGS)

dotfiles: ## Link dotfiles symlinks (40-dotfiles-link.sh)
	bash workstation/40-dotfiles-link.sh $(FLAGS)

mise-plugins: ## Mise plugin infrastructure for AI tools (50-mise-plugins.sh)
	bash workstation/50-mise-plugins.sh $(FLAGS)

# ── Lint & Standards Compliance ──────────────────────────────────────────────

markdownlint: ## Lint Markdown structure, fences, and typography
	python3 tools/markdown_check.py

readme-check: ## Verify README.md against README-TEMPLATE.md contract
	python3 tools/readme_check.py

plan-check: ## Verify docs/IMPLEMENTATION-PLAN.md against plan standard
	python3 tools/plan_check.py

link-check: ## Verify all internal Markdown links and anchors resolve
	python3 tools/link_check.py

lint: markdownlint readme-check plan-check link-check ## Run ShellCheck, Go format/vet, and Markdown/standards checks
	shellcheck install.sh bootstrap-dotfiles.sh scripts/*.sh workstation/*.sh tools/*.sh mise-plugins/*/bin/*
	@unformatted="$$(gofmt -l installer)"; \
	if [ -n "$$unformatted" ]; then \
		echo "gofmt required on: $$unformatted" >&2; \
		exit 1; \
	fi
	go -C installer vet ./...

# ── Test, Coverage, Fuzz & SBOM ──────────────────────────────────────────────

test: ## Run BATS unit tests locally (requires bats-core)
	bats tests/*.bats

test-go: ## Run Go unit tests for the installer
	go -C installer test -count=1 ./... -v

coverage: ## Enforce Go statement coverage threshold (>= 85%)
	@go -C installer test -count=1 -coverprofile=coverage.out ./... > installer/coverage.log
	@pct="$$(grep -oE 'coverage: [0-9.]+%' installer/coverage.log | grep -oE '[0-9.]+' | head -1)"; \
	echo "Installer statement coverage: $${pct}% (threshold: $(COVERAGE_THRESHOLD)%)"; \
	awk -v p="$$pct" -v t="$(COVERAGE_THRESHOLD)" 'BEGIN { if (p + 0 < t + 0) { exit 1 } }'

fuzz: ## Replay Go fuzz seed corpus (or mutate when FUZZTIME=10s is set)
	@if [ -n "$(FUZZTIME)" ]; then \
		for target in FuzzPacmanRegex FuzzRingLog FuzzHandleMetaFlags; do \
			go -C installer test -fuzz="^$${target}$$" -fuzztime="$(FUZZTIME)" ./...; \
		done; \
	else \
		go -C installer test -count=1 -run='^Fuzz' ./...; \
	fi

sbom: ## Generate CycloneDX 1.5 JSON SBOM from installer/go.mod into dist/
	@mkdir -p dist
	python3 tools/sbom_gen.py --version "$${VERSION:-0.0.3}" --output "dist/iceunit-$${VERSION:-0.0.3}.cdx.json"

demo: ## Render .github/demo.gif from .github/demo.tape via VHS
	$(MAKE) -f GNUmakefile build-bin
	vhs .github/demo.tape

check: lint coverage fuzz test ## Single validation gate: lint, coverage, fuzz replay, BATS, and FHS smoke
	$(MAKE) -f GNUmakefile install-smoke
	$(MAKE) -f GNUmakefile repro-check

test-docker: ## Run unit tests in Arch Linux Docker container
	docker build -f tests/Dockerfile.unit -t cachyos-unit-tests .
	docker run --rm cachyos-unit-tests

test-integration: ## Run integration tests in Arch Linux Docker container
	docker build -f tests/Dockerfile.integration -t cachyos-integration-tests .
	docker run --rm cachyos-integration-tests

test-all: check test-docker test-integration ## Run full check gate plus Arch Docker unit and integration tests

verify: ## Verify the health of the entire Iceunit installation
	bash scripts/99-verify-install.sh

# ── Docs ─────────────────────────────────────────────────────────────────────

docs: ## Start VitePress dev server
	npm run docs:dev

docs-build: ## Build VitePress site for production
	npm run docs:build

docs-preview: docs-build ## Build and preview VitePress site
	npm run docs:preview

# ── Clean ────────────────────────────────────────────────────────────────────

clean: ## Remove build artifacts
	rm -rf build dist installer/installer_bin installer/coverage.out installer/coverage.log docs/.vitepress/dist docs/.vitepress/cache node_modules
