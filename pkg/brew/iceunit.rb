# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT

class Iceunit < Formula
  desc "CachyOS T2 hardware enablement and Niri + Dux Shell installer for MacBookAir9,1"
  homepage "https://iceunit.com/"
  url "https://github.com/sebastienrousseau/iceunit/archive/refs/tags/v0.0.3.tar.gz"
  version "0.0.3"
  license any_of: ["Apache-2.0", "MIT"]

  depends_on "go" => :build

  def install
    ENV["CGO_ENABLED"] = "0"
    system "make", "-f", "GNUmakefile", "install", "PREFIX=#{prefix}", "VERSION=#{version}"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/iceunit --version")
  end
end
