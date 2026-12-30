# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT

Name:           iceunit
Version:        0.0.3
Release:        1%{?dist}
Summary:        CachyOS T2 hardware and Niri + Dux Shell installer for MacBookAir9,1
License:        Apache-2.0 OR MIT
URL:            https://iceunit.com/
Source0:        https://github.com/sebastienrousseau/iceunit/archive/refs/tags/v%{version}.tar.gz
BuildRequires:  golang >= 1.25.0
BuildRequires:  make
Requires:       bash >= 5.1

%description
Static Go TUI orchestrator and idempotent Bash modules for configuring thermal
control, Broadcom BCM4377b Wi-Fi recovery, TLP power profiles, and Niri + Dux
Shell Wayland desktop defaults on the 2020 Intel MacBook Air (MacBookAir9,1).

%prep
%autosetup -n %{name}-%{version}

%build
CGO_ENABLED=0 make -f GNUmakefile all VERSION=%{version}

%install
make -f GNUmakefile DESTDIR=%{buildroot} PREFIX=/usr install

%files
%license LICENSE LICENSE-APACHE LICENSE-MIT
%doc README.md CHANGELOG.md
%{_bindir}/iceunit
%{_prefix}/lib/iceunit/
%{_mandir}/man1/iceunit.1*
%{_datadir}/bash-completion/completions/iceunit
%{_datadir}/zsh/site-functions/_iceunit
%{_datadir}/fish/vendor_completions.d/iceunit.fish
