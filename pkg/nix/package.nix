# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT

{
  lib,
  buildGoModule,
  installShellFiles,
  bash,
}:

buildGoModule rec {
  pname = "iceunit";
  version = "0.0.3";

  src = ../..;
  modRoot = "installer";
  vendorHash = null;

  env.CGO_ENABLED = 0;

  nativeBuildInputs = [ installShellFiles ];
  propagatedBuildInputs = [ bash ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${version}"
  ];

  postInstall = ''
    mv $out/bin/installer $out/bin/iceunit
    mkdir -p $out/lib/iceunit
    cp -R scripts workstation mise-plugins install.sh bootstrap-dotfiles.sh $out/lib/iceunit/
    $out/bin/iceunit --manpage > iceunit.1
    installManPage iceunit.1
    installShellCompletion --cmd iceunit \
      --bash <($out/bin/iceunit --completions bash) \
      --zsh <($out/bin/iceunit --completions zsh) \
      --fish <($out/bin/iceunit --completions fish)
  '';

  meta = {
    description = "CachyOS T2 hardware enablement and Niri + Dux Shell installer for MacBookAir9,1";
    homepage = "https://iceunit.com/";
    license = with lib.licenses; [
      asl20
      mit
    ];
    mainProgram = "iceunit";
    platforms = lib.platforms.unix;
  };
}
