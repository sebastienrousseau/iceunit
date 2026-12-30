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

func TestHandleMetaFlagsHelp(t *testing.T) {
	for _, flag := range []string{"--help", "-h"} {
		var out, errBuf bytes.Buffer
		handled, code := handleMetaFlags([]string{flag}, &out, &errBuf)
		if !handled || code != 0 {
			t.Fatalf("expected handled=true code=0 for %s, got %v %d", flag, handled, code)
		}
		if !strings.Contains(out.String(), "--minimal") || !strings.Contains(out.String(), "--completions") {
			t.Errorf("help output missing expected flags: %s", out.String())
		}
	}
}

func TestHandleMetaFlagsVersion(t *testing.T) {
	for _, flag := range []string{"--version", "-V"} {
		var out, errBuf bytes.Buffer
		handled, code := handleMetaFlags([]string{flag}, &out, &errBuf)
		if !handled || code != 0 {
			t.Fatalf("expected handled=true code=0 for %s, got %v %d", flag, handled, code)
		}
		if !strings.HasPrefix(out.String(), "iceunit ") {
			t.Errorf("unexpected version output: %q", out.String())
		}
	}
}

func TestHandleMetaFlagsManpage(t *testing.T) {
	var out, errBuf bytes.Buffer
	handled, code := handleMetaFlags([]string{"--manpage"}, &out, &errBuf)
	if !handled || code != 0 {
		t.Fatalf("expected handled=true code=0, got %v %d", handled, code)
	}
	for _, want := range []string{".TH ICEUNIT 1", ".SH NAME", ".SH SYNOPSIS", "\\-\\-minimal"} {
		if !strings.Contains(out.String(), want) {
			t.Errorf("manpage missing %q", want)
		}
	}
}

func TestHandleMetaFlagsCompletions(t *testing.T) {
	for _, shell := range []string{"bash", "zsh", "fish"} {
		var out, errBuf bytes.Buffer
		handled, code := handleMetaFlags([]string{"--completions", shell}, &out, &errBuf)
		if !handled || code != 0 {
			t.Fatalf("expected success for %s, got handled=%v code=%d", shell, handled, code)
		}
		if !strings.Contains(out.String(), "iceunit") {
			t.Errorf("completion for %s missing 'iceunit'", shell)
		}

		out.Reset()
		handled, code = handleMetaFlags([]string{"--completions=" + shell}, &out, &errBuf)
		if !handled || code != 0 {
			t.Fatalf("expected success for --completions=%s", shell)
		}
	}
}

func TestHandleMetaFlagsCompletionsErrors(t *testing.T) {
	var out, errBuf bytes.Buffer
	handled, code := handleMetaFlags([]string{"--completions"}, &out, &errBuf)
	if !handled || code != 2 {
		t.Errorf("expected code 2 on missing shell arg, got %v %d", handled, code)
	}

	errBuf.Reset()
	handled, code = handleMetaFlags([]string{"--completions", "tcsh"}, &out, &errBuf)
	if !handled || code != 2 {
		t.Errorf("expected code 2 on unsupported shell, got %v %d", handled, code)
	}

	errBuf.Reset()
	handled, code = handleMetaFlags([]string{"--completions=tcsh"}, &out, &errBuf)
	if !handled || code != 2 {
		t.Errorf("expected code 2 on unsupported --completions=tcsh, got %v %d", handled, code)
	}
}

func TestHandleMetaFlagsPassthrough(t *testing.T) {
	var out, errBuf bytes.Buffer
	handled, code := handleMetaFlags([]string{"--yes", "--minimal", "--dry-run"}, &out, &errBuf)
	if handled || code != 0 {
		t.Errorf("expected passthrough for normal TUI flags, got %v %d", handled, code)
	}
}

func TestResolveProjectRootFHSLayout(t *testing.T) {
	tmp := t.TempDir()
	binDir := filepath.Join(tmp, "bin")
	libScripts := filepath.Join(tmp, "lib", "iceunit", "scripts")
	if err := os.MkdirAll(binDir, 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.MkdirAll(libScripts, 0o755); err != nil {
		t.Fatal(err)
	}
	fakeBin := filepath.Join(binDir, "iceunit")
	if err := os.WriteFile(fakeBin, []byte("#!/bin/sh\n"), 0o755); err != nil {
		t.Fatal(err)
	}

	orig := osExecutable
	defer func() { osExecutable = orig }()
	osExecutable = func() (string, error) { return fakeBin, nil }

	got, err := resolveProjectRoot()
	if err != nil {
		t.Fatalf("resolveProjectRoot failed: %v", err)
	}
	want, _ := filepath.EvalSymlinks(filepath.Join(tmp, "lib", "iceunit"))
	if got != want {
		t.Errorf("expected FHS lib/iceunit root %q, got %q", want, got)
	}
}

func TestRunHeadlessSuccess(t *testing.T) {
	root, err := resolveProjectRoot()
	if err != nil {
		t.Fatalf("resolveProjectRoot: %v", err)
	}
	scriptDir := filepath.Join(root, "installer", "testdata-exec")
	if err := os.MkdirAll(scriptDir, 0o755); err != nil {
		t.Fatal(err)
	}
	defer os.RemoveAll(scriptDir)

	okScript := filepath.Join(scriptDir, "headless-ok.sh")
	if err := os.WriteFile(okScript, []byte("#!/bin/bash\necho ok\n"), 0o755); err != nil {
		t.Fatal(err)
	}
	m := model{
		projectRoot: root,
		tasks:       []Task{{Category: "Headless OK", Software: "ok-pkg", Path: "installer/testdata-exec/headless-ok.sh", Weight: 1.0}},
	}
	var out, errBuf bytes.Buffer
	code := runHeadless(m, &out, &errBuf)
	if code != 0 {
		t.Fatalf("expected exit 0, got %d (%s)", code, errBuf.String())
	}
	if !strings.Contains(out.String(), "Headless OK") {
		t.Errorf("unexpected headless stdout: %q", out.String())
	}
}

func TestRunHeadlessFailure(t *testing.T) {
	root, err := resolveProjectRoot()
	if err != nil {
		t.Fatalf("resolveProjectRoot: %v", err)
	}
	m := model{
		projectRoot: root,
		tasks:       []Task{{Category: "Headless Fail", Software: "bad-pkg", Path: "installer/testdata-exec/missing-headless.sh", Weight: 1.0}},
	}
	var out, errBuf bytes.Buffer
	code := runHeadless(m, &out, &errBuf)
	if code != 1 {
		t.Fatalf("expected exit 1, got %d", code)
	}
	if !strings.Contains(errBuf.String(), "Headless Fail") {
		t.Errorf("unexpected headless stderr: %q", errBuf.String())
	}
}

func TestProbeControllingTTYHeadlessEnv(t *testing.T) {
	t.Setenv("ICEUNIT_HEADLESS", "1")
	if probeControllingTTY() {
		t.Error("expected probeControllingTTY()=false when ICEUNIT_HEADLESS=1")
	}
}
