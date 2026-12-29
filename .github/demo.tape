# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# VHS recipe for recording the iceunit CLI & dry-run preview demo.
# Render with: vhs .github/demo.tape

Output .github/demo.gif
Set Shell "bash"
Set FontSize 16
Set Width 1100
Set Height 560
Set Padding 24
Set Theme "Catppuccin Mocha"

Type "./build/bin/iceunit --version && ./build/bin/iceunit --help"
Enter
Sleep 2.5s

Type "SKIP_T2_CHECK=1 bash install.sh --minimal --dry-run"
Enter
Sleep 4s
