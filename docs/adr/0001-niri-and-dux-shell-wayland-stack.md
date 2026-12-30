<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# ADR 0001: Replace GNOME + GDM with Niri, Dux Shell, and greetd-tuigreet

- **Status**: Accepted
- **Date**: 2026-12-29
- **Deciders**: Sebastien Rousseau

## Context

`MacBookAir9,1` ships with dual-core or quad-core 10th-Gen Intel Ice Lake Y-series
processors (`9W-10W` TDP), passive-heatsink thermal coupling, a `2560x1600`
(`16:10`) Retina panel, and 8 GB or 16 GB of soldered LPDDR4X memory. Under
Iceunit `<= v0.0.2`, `gdm` + `gnome-shell` + XWayland + six GNOME Shell
extensions consumed ~1.45-1.80 GB of RAM at idle, suffered extension breakage on
upstream GNOME point releases, and required manual fractional-scaling overrides.

CachyOS now packages both **`niri`** (scrollable-tiling Wayland compositor with
native fractional scaling and touchpad gesture physics) and **`dux-shell`**
(`dms`, a Quickshell/Qt6 Material 3 desktop shell providing Spotlight, Control
Center, notifications, OSD, lock screen, and D-Bus power profile integration) in
official repositories alongside **`greetd`** and **`greetd-tuigreet`**.

## Decision

1. Replace GNOME and GDM completely with **`niri` + `dux-shell` +
   `xwayland-satellite`** as Iceunit's sole supported desktop stack.
2. Use **`greetd` + `greetd-tuigreet`** from official Arch/CachyOS `extra`
   repositories (zero AUR build dependencies for login) configured to launch
   `niri-session` and unlock `gnome-keyring` via `pam_gnome_keyring.so`.
3. Configure `eDP-1` (`2560x1600`) at **`1.6` fractional scale** (`1600x1000`
   logical resolution), map Apple **`Command (⌘)`** as Niri `Mod`/`Super`, and
   set `hid_apple` `fnmode=1` so media and brightness keys work natively.
4. Validate generated KDL syntax at provision time with `niri validate -c`.

## Consequences

- **Positive**: Idle cold-boot RAM drops from ~1.45-1.80 GB to ~480-650 MB; zero
  GNOME extension breakage; zero AUR packages required for login or desktop
  shell; crisp native Wayland Retina rendering across Ghostty, browsers, and Qt6.
- **Negative / Trade-offs**: Users upgrading from Iceunit `<= v0.0.2` must
  disable `gdm.service` during migration (documented in `docs/MIGRATION.md`).
