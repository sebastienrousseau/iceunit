---
description: Overview of workstation provisioning scripts for Niri, Dux Shell, AI development, DevOps, and Security.
verifiedOn: 2026-12-29
---

# Workstation Overview

Alongside the core T2 hardware scripts in `scripts/`, Iceunit provides modular workstation provisioning scripts in `workstation/`.

## Available Modules

| Script | Purpose | Status | Run As | Docs |
|---|---|---|---|---|
| [`05-desktop-base.sh`](/workstation/05-desktop-base) | Niri, Dux Shell, `greetd-tuigreet`, Portals & Fonts | **Recommended** | `make desktop` | [Reference](/workstation/05-desktop-base) |
| [`10-niri-setup.sh`](/workstation/10-niri-setup) | `MacBookAir9,1` Retina 1.6x `config.kdl` & DMS Setup | **Recommended** | `make niri` | [Reference](/workstation/10-niri-setup) |
| [`00-ai-dev-workstation.sh`](/workstation/00-ai-dev-workstation) | AI/LLM & Dev Stack | Optional | `make ai-dev` | [Reference](/workstation/00-ai-dev-workstation) |
| [`20-devops-tools.sh`](/workstation/20-devops-tools) | K8s & Terraform Stack | Optional | `make devops` | [Reference](/workstation/20-devops-tools) |
| [`30-security-tools.sh`](/workstation/30-security-tools) | Firewall & Secrets | Optional | `make security` | [Reference](/workstation/30-security-tools) |
| [`40-dotfiles-link.sh`](/workstation/40-dotfiles-link) | Symbolic Config Links | Optional | `make dotfiles` | [Reference](/workstation/40-dotfiles-link) |
| [`50-mise-plugins.sh`](/workstation/50-mise-plugins) | Mise Plugin Infrastructure | Optional | `make mise-plugins` | [Reference](/workstation/50-mise-plugins) |

## Integration

The unified interactive installer (`sudo make install`) runs both core hardware scripts and workstation modules in dependency order. Any module can also be run individually via its Makefile target (for example `make desktop`, `make niri`, or `make niri DRY_RUN=1`).

## Design Principles

- **Zero AUR Requirement for Core Desktop**: `niri`, `dux-shell`, `xwayland-satellite`, `greetd`, `greetd-tuigreet`, `matugen`, and `tlp-pd` install directly from official Arch/CachyOS `extra` repositories.
- **System-Aware**: Scripts detect existing configurations, back up files before modifying them, and skip redundant work.
- **Idempotent**: Safe to run repeatedly across CachyOS rolling upgrades.
