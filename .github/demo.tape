# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Rendered by `make demo` into .github/demo.gif using Charmbracelet VHS.
# Exercises the compiled `iceunit` Bubble Tea TUI against an isolated local
# fixture workspace created by tools/demo_workspace.sh.

Output .github/demo.gif
Set Shell "bash"
Set FontSize 16
Set Width 1200
Set Height 640
Set Padding 24
Set TypingSpeed 28ms
Set Theme "Catppuccin Mocha"

Hide
Type "export STAGE=$(mktemp -d /tmp/iceunit-demo.XXXX) && bash tools/demo_workspace.sh $STAGE && export PATH=$STAGE/bin:$PATH && cd $STAGE/iceunit && export PS1='[tty1 macbook-air ~/iceunit]$ ' && clear"
Enter
Sleep 500ms
Show

Type "iceunit --version && iceunit --help | head -n 11"
Enter
Sleep 2s

Type "bash install.sh --minimal"
Enter
Sleep 7.5s
