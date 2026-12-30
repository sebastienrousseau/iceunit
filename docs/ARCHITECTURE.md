<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Architecture

`iceunit` is a layered hardware-enablement and Wayland workstation provisioning
system for **CachyOS** on the **2020 Intel MacBook Air (`MacBookAir9,1`, Apple
T2 security chip)**. It combines a static Go TUI orchestrator (`installer/`)
with idempotent, independently testable Bash modules (`scripts/`,
`workstation/`, `mise-plugins/`) and a 40+ point verification engine.

## 1. Layered System Topology

*Fig 1: iceunit layered provisioning architecture from bootstrap to MacBookAir9,1 hardware and Niri + Dux Shell desktop.*

```mermaid
flowchart TD
    classDef entry fill:#1E3A8A,stroke:#1D4ED8,stroke-width:2px,color:#FFFFFF
    classDef core fill:#065F46,stroke:#047857,stroke-width:2px,color:#FFFFFF
    classDef desk fill:#5B21B6,stroke:#6D28D9,stroke-width:2px,color:#FFFFFF
    classDef audit fill:#9A3412,stroke:#C2410C,stroke-width:2px,color:#FFFFFF

    subgraph L1["Layer 1: Unified Entry & Static TUI"]
        A1["install.sh (sudo elevation + Go/Make bootstrap)"]:::entry
        A2["iceunit TUI (Bubble Tea + 100-line ringLog)"]:::entry
    end

    subgraph L2["Layer 2: Core T2 Hardware Plane (scripts/)"]
        B1["00-system-init + 01-thermal-setup (mbpfan + RAPL)"]:::core
        B2["02-wifi-firmware (BCM4377b + 0x82000 + iwd)"]:::core
        B3["03-optimise + 04-bootloader (TLP, PipeWire, Limine)"]:::core
    end

    subgraph L3["Layer 3: Wayland Workstation Plane (workstation/)"]
        C1["05-desktop-base (greetd-tuigreet, Niri, dux-shell)"]:::desk
        C2["10-niri-setup (Retina 1.6x KDL, Ghostty, HiDPI env)"]:::desk
        C3["Optional Profile Modules (AI, DevOps, UFW, Vault)"]:::desk
    end

    subgraph L4["Layer 4: Verification & Auto-Heal"]
        D1["99-verify-install.sh (40+ checks & --auto-fix)"]:::audit
    end

    A1 -->|compiles or runs| A2
    A2 -->|executes CoreOnly first| B1
    B1 -->|thermal safe| B2
    B2 -->|network converged| B3
    B3 -->|kernel & power ready| C1
    C1 -->|packages installed| C2
    C2 ===>|full profile only| C3
    C2 -->|minimal profile| D1
    C3 -->|converged state| D1
```

**Color Legend**

| Fill Swatch | Semantic Layer | Responsibility |
| :--- | :--- | :--- |
| Deep Blue (`#1E3A8A`) | Entry & Orchestration | Privilege elevation, toolchain bootstrap, weighted progress, CLI asset generation |
| Emerald (`#065F46`) | T2 Hardware Plane | Apple SMC fan control, Broadcom PCIe firmware, Ice Lake kernel/TLP/PipeWire tuning |
| Violet (`#5B21B6`) | Wayland Desktop Plane | `greetd`, `niri`, `dux-shell`, Retina `1.6x` KDL, optional workstation stacks |
| Amber (`#9A3412`) | Verification Plane | Non-destructive scorecard audit and targeted `--auto-fix` drift remediation |

**Connector Legend**

| Connector | Meaning |
| :--- | :--- |
| `-->` (solid arrow) | Mandatory sequential execution dependency across both `full` and `--minimal` profiles |
| `===>` (thick arrow) | Conditional execution path active only when `ICEUNIT_PROFILE=full` (default) |

*Terms & units:* **T2** = Apple T2 Security Chip (`apple_bce` / `t2bce` VHCI & audio bridge); **RAPL** = Intel Running Average Power Limit; **KDL** = KDL Document Language used by Niri; **VHCI** = Virtual Host Controller Interface exposing the internal keyboard and Force Touch trackpad.

---

## 2. Execution & Firmware Recovery Lifecycle

*Fig 2: Self-healing Broadcom BCM4377b Wi-Fi recovery and idempotent module execution sequence.*

```mermaid
sequenceDiagram
    actor User as Operator (TTY1)
    participant Boot as install.sh
    participant TUI as iceunit (Go TUI)
    participant Therm as 01-thermal-setup.sh
    participant Wifi as 02-wifi-firmware.sh
    participant Desk as 05 & 10 Niri/Dux
    participant Audit as 99-verify-install.sh

    User->>Boot: bash install.sh [--minimal]
    Boot->>Boot: Elevate sudo (preserve SUDO_USER) & cache binary
    Boot->>TUI: Run iceunit --yes
    TUI->>Therm: Configure mbpfan (55C..80C) & disable t2fanrd
    Therm-->>TUI: Active cooling online
    TUI->>Wifi: Verify /lib/firmware/brcm/brcmfmac4377b3-pcie.*
    alt Firmware missing on rootfs
        Wifi->>Wifi: Restore local backup -> Apple EFI -> SHA-256 arch-mact2 pkg
    end
    Wifi->>Wifi: Write brcmfmac 0x82000 quirk & NetworkManager iwd backend
    Wifi-->>TUI: 5 GHz Wi-Fi stabilised
    TUI->>Desk: Batch install greetd + niri + dux-shell & validate 1.6x KDL
    Desk-->>TUI: Wayland session validated
    TUI-->>Boot: All modules exited 0
    Boot->>Audit: Run 99-verify-install.sh
    Audit-->>User: 40+ checks green (ready for sudo reboot)
```

**Color Legend**

| Participant Group | Scope |
| :--- | :--- |
| `Operator` / `install.sh` | Unprivileged-to-privileged transition preserving real user identity (`SUDO_USER`) |
| `iceunit (Go TUI)` | Concurrent stdout/stderr scanner, `pacman` progress parser, bounded 100-line error ring |
| `01-thermal` / `02-wifi` / `05 & 10` | Idempotent Bash modules writing atomic configs with `.bak` backups |
| `99-verify-install.sh` | Post-flight invariant verifier reporting pass, warn, or pending-reboot items |

**Connector Legend**

| Connector | Meaning |
| :--- | :--- |
| `->>` (solid synchronous call) | Subprocess invocation (`bash <module> --yes`) or state mutation |
| `-->>` (return arrow) | Exit status `0` and captured ring-buffer diagnostic summary |

*Terms & units:* **`0x82000`** = `brcmfmac` `feature_disable` bitmask disabling broken firmware offload features on `BCM4377b`; **ESP** = EFI System Partition (`C12A7328-F81F-11D2-BA4B-00A0C93EC93B`); **1.6x** = Niri fractional scale rendering `2560x1600` physical pixels as a `1600x1000` logical workspace.

---

## 3. Load-Bearing Design Invariants

1. **Thermal Safety Precedes Compilation and Downloads**: `MacBookAir9,1` uses a
   chassis fan without a direct heatpipe to the `i5-1030NG7` die. Running
   `01-thermal-setup.sh` second ensures `mbpfan` spins the blower early and
   `thermald` enforces Intel RAPL package power limits before heavy package
   unpacking begins.
2. **Dual T2 Bridge Compatibility (`apple_bce` + `t2bce`)**: CachyOS and
   `linux-t2` kernels package the T2 bridge either as monolithic `apple_bce` or
   split `t2bce_core` / `t2bce_vhci` / `t2bce_audio` modules. Every preflight,
   suspend unit (`macbook-suspend-fix.service`), maintenance check, and health
   audit inspects both names.
3. **Never Unload `brcmfmac` Across Suspend**: unloading `brcmfmac` on
   `BCM4377b` triggers PCIe bus wedging on resume; `macbook-suspend-fix.service`
   cycles only the VHCI/audio bridge while `iwd` handles clean WPA2/WPA3
   reassociation.
4. **Privilege Separation via `SUDO_USER`**: system scripts run as `root`, while
   user-scoped modules (`10-niri-setup.sh`, `00-ai-dev-workstation.sh`,
   `40-dotfiles-link.sh`, `50-mise-plugins.sh`) resolve the target user's home
   directory from `getent passwd "$SUDO_USER"` and preserve user ownership.
5. **Single Source of Truth for CLI Metadata**: `installer/cli.go` defines flags
   once (`cliOptions`) and generates `--help`, `iceunit.1` (`--manpage`), and
   `bash`/`zsh`/`fish` completions (`--completions`) directly from that table.
