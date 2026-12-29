// SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
// SPDX-License-Identifier: Apache-2.0 OR MIT

package main

import (
	"fmt"
	"io"
	"os"
	"strings"
)

// version is stamped at build time via -ldflags="-X main.version=X.Y.Z".
var version = "0.0.3"

type cliFlag struct {
	Long  string
	Short string
	Arg   string
	Desc  string
}

var cliOptions = []cliFlag{
	{Long: "--minimal", Desc: "Install core T2 hardware fixes, Niri, Dux Shell, and greetd only"},
	{Long: "--dry-run", Desc: "Preview module actions without modifying system state"},
	{Long: "--yes", Desc: "Run non-interactively and accept safe defaults"},
	{Long: "--completions", Arg: "SHELL", Desc: "Print shell completion script for bash, zsh, or fish"},
	{Long: "--manpage", Desc: "Print troff manual page (iceunit.1) to standard output"},
	{Long: "--version", Short: "-V", Desc: "Print iceunit version and exit"},
	{Long: "--help", Short: "-h", Desc: "Print usage summary and exit"},
}

var hasControllingTTY = probeControllingTTY

func probeControllingTTY() bool {
	if os.Getenv("ICEUNIT_HEADLESS") == "1" {
		return false
	}
	f, err := os.OpenFile("/dev/tty", os.O_RDWR, 0)
	if err != nil {
		return false
	}
	_ = f.Close()
	return true
}

// runHeadless executes all tasks sequentially without opening /dev/tty so
// unattended CI, container builds, and non-interactive SSH sessions succeed.
func runHeadless(m model, stdout, stderr io.Writer) int {
	total := len(m.tasks)
	for i, task := range m.tasks {
		msg := executeTask(task, m.projectRoot)()
		res, ok := msg.(taskCompletedMsg)
		if ok && res.err != nil {
			_, _ = fmt.Fprintf(stderr, "[%d/%d] ✗ %s (%v)\n", i+1, total, task.Category, res.err)
			return 1
		}
		_, _ = fmt.Fprintf(stdout, "[%d/%d] ✓ %s (%s)\n", i+1, total, task.Category, task.Software)
	}
	_, _ = fmt.Fprintf(stdout, "✓ Successfully configured %d Iceunit modules\n", total)
	return 0
}

// handleMetaFlags processes non-TUI flags (--help, --version, --manpage,
// --completions) so CLI metadata and package smoke checks work without a TTY.
func handleMetaFlags(args []string, stdout, stderr io.Writer) (bool, int) {
	for i := 0; i < len(args); i++ {
		switch args[i] {
		case "--help", "-h":
			_, _ = io.WriteString(stdout, renderHelp())
			return true, 0
		case "--version", "-V":
			_, _ = fmt.Fprintf(stdout, "iceunit %s\n", version)
			return true, 0
		case "--manpage":
			_, _ = io.WriteString(stdout, renderManpage())
			return true, 0
		case "--completions":
			if i+1 >= len(args) {
				_, _ = fmt.Fprintln(stderr, "error: --completions requires SHELL (bash, zsh, or fish)")
				return true, 2
			}
			out, err := renderCompletion(args[i+1])
			if err != nil {
				_, _ = fmt.Fprintf(stderr, "error: %v\n", err)
				return true, 2
			}
			_, _ = io.WriteString(stdout, out)
			return true, 0
		default:
			if after, ok := strings.CutPrefix(args[i], "--completions="); ok {
				out, err := renderCompletion(after)
				if err != nil {
					_, _ = fmt.Fprintf(stderr, "error: %v\n", err)
					return true, 2
				}
				_, _ = io.WriteString(stdout, out)
				return true, 0
			}
		}
	}
	return false, 0
}

func renderHelp() string {
	var b strings.Builder
	b.WriteString("iceunit - CachyOS T2 hardware and Niri + Dux Shell installer for MacBookAir9,1\n\n")
	b.WriteString("Usage:\n  iceunit [OPTIONS]\n\nOptions:\n")
	for _, opt := range cliOptions {
		label := opt.Long
		if opt.Short != "" {
			label = opt.Short + ", " + opt.Long
		}
		if opt.Arg != "" {
			label += " <" + opt.Arg + ">"
		}
		fmt.Fprintf(&b, "  %-28s %s\n", label, opt.Desc)
	}
	b.WriteString("\nEnvironment:\n")
	b.WriteString("  ICEUNIT_PROFILE=minimal      Equivalent to --minimal\n")
	b.WriteString("  SKIP_T2_CHECK=1              Bypass apple_bce / t2bce kernel module preflight\n")
	return b.String()
}

func renderManpage() string {
	var b strings.Builder
	fmt.Fprintf(&b, ".TH ICEUNIT 1 \"2026-12-29\" \"iceunit %s\" \"User Commands\"\n", version)
	b.WriteString(".SH NAME\niceunit \\- CachyOS T2 hardware and Niri + Dux Shell installer for MacBookAir9,1\n")
	b.WriteString(".SH SYNOPSIS\n.B iceunit\n[\\fIOPTIONS\\fR]\n")
	b.WriteString(".SH DESCRIPTION\n")
	b.WriteString(".B iceunit\nprovisions and verifies CachyOS on the 2020 Intel MacBook Air (MacBookAir9,1) ")
	b.WriteString("with the Apple T2 security chip, configuring mbpfan thermal control, Broadcom ")
	b.WriteString("BCM4377b Wi-Fi firmware and iwd backend, TLP + tlp-pd power management, ")
	b.WriteString("Limine bootloader parameters, and a Retina 1.6x Niri + Dux Shell Wayland desktop.\n")
	b.WriteString(".SH OPTIONS\n")
	for _, opt := range cliOptions {
		b.WriteString(".TP\n.B ")
		if opt.Short != "" {
			b.WriteString(strings.ReplaceAll(opt.Short, "-", "\\-") + "\\fR, \\fB")
		}
		b.WriteString(strings.ReplaceAll(opt.Long, "-", "\\-"))
		if opt.Arg != "" {
			b.WriteString("\\fR \\fI" + opt.Arg + "\\fR")
		}
		b.WriteString("\n" + opt.Desc + ".\n")
	}
	b.WriteString(".SH ENVIRONMENT\n.TP\n.B ICEUNIT_PROFILE\nSet to \\fBminimal\\fR to run only core T2 and Niri + Dux Shell modules.\n")
	b.WriteString(".TP\n.B SKIP_T2_CHECK\nSet to \\fB1\\fR to bypass the apple_bce / t2bce kernel module check.\n")
	b.WriteString(".SH SEE ALSO\nhttps://iceunit.com/\n")
	return b.String()
}

func renderCompletion(shell string) (string, error) {
	switch strings.ToLower(strings.TrimSpace(shell)) {
	case "bash":
		return renderBashCompletion(), nil
	case "zsh":
		return renderZshCompletion(), nil
	case "fish":
		return renderFishCompletion(), nil
	default:
		return "", fmt.Errorf("unsupported shell %q (expected bash, zsh, or fish)", shell)
	}
}

func renderBashCompletion() string {
	flags := make([]string, 0, len(cliOptions)*2)
	for _, opt := range cliOptions {
		flags = append(flags, opt.Long)
		if opt.Short != "" {
			flags = append(flags, opt.Short)
		}
	}
	return fmt.Sprintf(`# bash completion for iceunit
_iceunit() {
    local cur prev
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"
    if [[ "$prev" == "--completions" ]]; then
        COMPREPLY=( $(compgen -W "bash zsh fish" -- "$cur") )
        return 0
    fi
    COMPREPLY=( $(compgen -W "%s" -- "$cur") )
}
complete -F _iceunit iceunit
`, strings.Join(flags, " "))
}

func renderZshCompletion() string {
	var b strings.Builder
	b.WriteString("#compdef iceunit\n\n_iceunit() {\n  _arguments \\\n")
	for i, opt := range cliOptions {
		suffix := " \\\n"
		if i == len(cliOptions)-1 {
			suffix = "\n"
		}
		if opt.Arg == "SHELL" {
			fmt.Fprintf(&b, "    '%s[%s]:shell:(bash zsh fish)'%s", opt.Long, opt.Desc, suffix)
		} else {
			fmt.Fprintf(&b, "    '%s[%s]'%s", opt.Long, opt.Desc, suffix)
		}
	}
	b.WriteString("}\n\n_iceunit \"$@\"\n")
	return b.String()
}

func renderFishCompletion() string {
	var b strings.Builder
	b.WriteString("# fish completion for iceunit\n")
	for _, opt := range cliOptions {
		longName := strings.TrimPrefix(opt.Long, "--")
		shortFlag := ""
		if opt.Short != "" {
			shortFlag = " -s " + strings.TrimPrefix(opt.Short, "-")
		}
		extra := ""
		if opt.Arg == "SHELL" {
			extra = " -r -a 'bash zsh fish'"
		}
		fmt.Fprintf(&b, "complete -c iceunit%s -l %s%s -d '%s'\n", shortFlag, longName, extra, opt.Desc)
	}
	return b.String()
}
