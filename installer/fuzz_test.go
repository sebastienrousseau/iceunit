// SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
// SPDX-License-Identifier: Apache-2.0 OR MIT

package main

import (
	"bytes"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func loadFuzzSeeds(f *testing.F, filename string, fallbacks ...string) {
	f.Helper()
	data, err := os.ReadFile(filepath.Join("..", "fuzz", filename))
	if err == nil {
		for line := range strings.SplitSeq(string(data), "\n") {
			if line != "" {
				f.Add(line)
			}
		}
		return
	}
	for _, s := range fallbacks {
		f.Add(s)
	}
}

func FuzzPacmanRegex(f *testing.F) {
	loadFuzzSeeds(f, "pacman-lines.txt",
		"(1/47) installing niri",
		"(12/47) upgrading linux-cachyos",
		"[INFO] Synchronising package databases...",
	)
	f.Fuzz(func(t *testing.T, line string) {
		matches := pacmanRegex.FindStringSubmatch(line)
		if len(matches) > 0 && len(matches) < 3 {
			t.Fatalf("unexpected submatch count %d for %q", len(matches), line)
		}
	})
}

func FuzzRingLog(f *testing.F) {
	loadFuzzSeeds(f, "ringlog-lines.txt",
		"first\nsecond\nthird",
		"a\nb\nc\nd\ne\nf\ng",
	)
	f.Fuzz(func(t *testing.T, payload string) {
		r := newRingLog(5)
		items := strings.Split(payload, "\n")
		for _, item := range items {
			r.Add(item)
		}
		got := r.Lines()
		if len(got) > 5 {
			t.Fatalf("ringLog exceeded capacity 5: %d", len(got))
		}
		if len(items) > 0 && len(got) == 0 {
			t.Fatal("ringLog returned empty slice after Add")
		}
	})
}

func FuzzHandleMetaFlags(f *testing.F) {
	loadFuzzSeeds(f, "cli-flags.txt",
		"--help",
		"--version",
		"--manpage",
		"--completions=bash",
		"--completions=zsh",
		"--completions=fish",
		"--yes --minimal --dry-run",
	)
	f.Fuzz(func(t *testing.T, raw string) {
		args := strings.Fields(raw)
		var out, errBuf bytes.Buffer
		handled, code := handleMetaFlags(args, &out, &errBuf)
		if !handled && code != 0 {
			t.Fatalf("unhandled flags returned non-zero code %d", code)
		}
		filtered := scriptArgs(args)
		for _, arg := range filtered {
			if arg == "--minimal" {
				t.Fatal("scriptArgs leaked --minimal flag")
			}
		}
	})
}
