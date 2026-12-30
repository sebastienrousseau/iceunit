---
description: Complete guide to installing and optimising CachyOS with Niri and Dux Shell on the 2020 Intel MacBook Air with T2 chip.
layout: home

hero:
  name: "Iceunit"
  text: "CachyOS + Niri + Dux Shell"
  tagline: Complete guide and automation suite for the 2020 Intel MacBook Air (MacBookAir9,1) with Apple T2 chip. Scrollable Wayland tiling, Material 3 shell, and hardware-tuned reliability.
  image:
    src: /hero-macbook.svg
    alt: MacBook Air with CachyOS, Niri, and Dux Shell
  actions:
    - theme: brand
      text: Get Started
      link: /guide/introduction
    - theme: alt
      text: View Scripts
      link: /scripts/overview
    - theme: alt
      text: GitHub
      link: https://github.com/sebastienrousseau/iceunit

features:
  - icon: 🪟
    title: Niri + Dux Shell
    details: Scrollable-tiling Wayland compositor tuned for the 2560x1600 Retina display (1.6x scale), paired with Dux Shell (dms) Material 3 theming and greetd-tuigreet.

  - icon: 🌡️
    title: Thermal Fixed
    details: mbpfan configured for the APP0001:00 ACPI fan path with conflict protection against t2fanrd. Fan ramps from 2700 to 8000 RPM based on real core temperatures.

  - icon: 📡
    title: Wi-Fi & Bluetooth
    details: Broadcom BCM4377b firmware management paired with the brcmfmac offload fix (feature_disable=0x82000) and NetworkManager iwd backend for rock-solid 5 GHz Wi-Fi.

  - icon: 🔐
    title: Encrypted Vault
    details: LUKS2-encrypted BTRFS loopback container for source code mounted at ~/Code, with automatic LUKS header backup.

  - icon: 🥾
    title: Limine Bootloader
    details: Limine with limine-snapper-sync for instant BTRFS snapshot booting and optional rEFInd dual-boot support alongside macOS.

  - icon: ⚡
    title: Ice Lake & T2 Tuned
    details: Supports both apple_bce and modular t2bce kernel drivers, intel_iommu=on iommu=pt, TLP + tlp-pd D-Bus power profiles, PipeWire audio, and hid_apple fnmode=1.
---

<p align="center">
  <img src="/banner.svg" alt="Iceunit (ICU) Banner" width="100%">
  <br>
  <b>Turbocharge your T2 MacBook Air 2020 (Intel)</b>
</p>
