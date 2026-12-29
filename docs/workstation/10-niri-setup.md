---
description: 10-niri-setup.sh deploys MacBook Air 2020 (MacBookAir9,1) Retina 1.6x scaling, Force Touch trackpad settings, Dux Shell (dms) modular KDL includes, lid-close locking, and hardware keybindings for Niri.
verifiedOn: 2026-12-29
---

# 10-niri-setup.sh

**Status: Recommended**

Configures the **Niri** scrollable-tiling Wayland compositor and **Dux Shell (`dux-shell` / `dms`)** specifically for the 2020 Intel MacBook Air (`MacBookAir9,1`).

## Usage

```bash
# Via Makefile
make niri

# Direct invocation
bash workstation/10-niri-setup.sh [--dry-run] [--yes] [--force] [--help]
```

| Flag | Description |
|---|---|
| `--dry-run` | Preview all actions without modifying files |
| `--yes` | Non-interactive execution |
| `--force` | Back up and regenerate `config.kdl` and `dms/outputs.kdl` even if already managed by Iceunit |
| `--help` | Show usage information and exit |

## What It Does

1. **Retina Display Output (`~/.config/niri/dms/outputs.kdl`)** — configures internal panel `eDP-1` at native `2560x1600` with **`scale 1.6`** (`1600x1000` logical workspace). Storing the output block in `dms/outputs.kdl` allows Dux Shell Display Settings to adjust external USB-C monitors natively without duplicate `output` blocks.
2. **MacBookAir9,1 Niri Config (`~/.config/niri/config.kdl`)** — backs up any stock `/etc/skel` configuration (`config.kdl.bak`, removing conflicting Waybar autostart) and writes the Iceunit configuration:
   - **Force Touch Trackpad**: `tap`, `dwt` (disable-while-typing), `natural-scroll`, `clickfinger`, `adaptive` acceleration.
   - **Modular Dux Shell Includes**: `optional=true` includes for `dms/colors.kdl`, `dms/layout.kdl`, `dms/alttab.kdl`, `dms/cursor.kdl`, `dms/outputs.kdl`, `dms/windowrules.kdl`, and `dms/binds.kdl`.
   - **Lid-Close Auto-Lock**: binds Niri `switch-events { lid-close }` to `dms ipc call lock lock`.
   - **Hardware Backlight & Audio**: routes volume, mic mute, and Retina brightness through `dms ipc call` (`allow-when-locked=true`), and drives the keyboard backlight (`smc::kbd_backlight` / `apple::kbd_backlight`) via `brightnessctl`.
3. **Systemd User Autostart & DMS Setup** — links `/usr/lib/systemd/user/dms.service` into `~/.config/systemd/user/niri.service.wants/dms.service` and runs `dms setup` when `dms` is installed.
4. **Syntax Validation** — runs `niri validate -c ~/.config/niri/config.kdl` when `niri` is installed to guarantee a valid boot configuration.

## Keybindings Reference (`Mod` = `Command ⌘`)

| Shortcut | Action |
|---|---|
| `⌘ + Return` | Launch `ghostty` terminal |
| `⌘ + Space` | Toggle Dux Shell Spotlight (`dms ipc call spotlight toggle`) |
| `⌘ + ,` | Toggle Dux Shell Settings (`dms ipc call settings toggle`) |
| `⌘ + Shift + V` | Toggle Clipboard History (`dms ipc call clipboard toggle`) |
| `⌘ + N` | Toggle Notification Center (`dms ipc call notifications toggle`) |
| `⌘ + Shift + C` | Toggle Control Center (`dms ipc call control-center toggle`) |
| `⌘ + Shift + P` | Toggle Power Menu (`dms ipc call powermenu toggle`) |
| `⌘ + Ctrl + Q` / `⌘ + Alt + L` | Lock screen (`dms ipc call lock lock`) |
| `⌘ + E` | Open `nautilus` file manager |
| `⌘ + Shift + 3` / `4` / `5` | Fullscreen, interactive region, or window screenshot |
| `⌘ + H/J/K/L` or Arrows | Focus columns left/right and windows/workspaces up/down |
| `⌘ + Shift + H/J/K/L` | Move columns/windows |
| `⌘ + 1..9` / `⌘ + Ctrl + 1..9` | Focus workspace `1..9` / Move column to workspace `1..9` |
| `⌘ + R` / `F` / `Shift + F` | Cycle column width / Maximize column / Fullscreen window |
| `⌘ + [` / `]` | Consume or expel window into/from column |
| `⌘ + O` | Toggle Niri Overview |
| `⌘ + Q` | Close focused window |

## Files Modified

| Path | Purpose |
|---|---|
| `~/.config/niri/config.kdl` | Primary Niri compositor configuration |
| `~/.config/niri/dms/outputs.kdl` | Retina `eDP-1` `2560x1600` @ `1.6x` output block |
| `~/.config/systemd/user/niri.service.wants/dms.service` | Autostarts Dux Shell with `niri-session` |

::: tip Source
View the full source on [GitHub](https://github.com/sebastienrousseau/iceunit/blob/main/workstation/10-niri-setup.sh).
:::
