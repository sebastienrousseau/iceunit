#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT
"""Zero-dependency markdownlint check enforcing fenced languages and clean structure."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SKIP_PARTS = {".git", "node_modules", "build", "dist", "vendor", "cache"}
FENCE_RE = re.compile(r"^[ \t]*(`{3,}|~{3,})(.*)$")
HEADING_RE = re.compile(r"^(#{1,6})\s+\S")


def iter_markdown_files(root: Path) -> list[Path]:
    files: list[Path] = []
    for path in sorted(root.rglob("*.md")):
        rel = path.relative_to(root)
        if SKIP_PARTS & set(rel.parts):
            continue
        if rel.parts[:2] == (".github", "ISSUE_TEMPLATE"):
            continue
        files.append(path)
    return files


def check_file(path: Path) -> list[str]:
    rel = path.relative_to(ROOT).as_posix()
    text = path.read_text(encoding="utf-8")
    issues: list[str] = []
    if text and not text.endswith("\n"):
        issues.append(f"{rel}: missing trailing newline (MD047)")

    in_fence = False
    fence_marker = ""
    prev_level = 0
    for lineno, line in enumerate(text.splitlines(), 1):
        m = FENCE_RE.match(line)
        if m:
            ticks, info = m.group(1), m.group(2).strip()
            if not in_fence:
                in_fence = True
                fence_marker = ticks[0] * len(ticks)
                if not info:
                    issues.append(f"{rel}:{lineno}: fenced code block missing language tag (MD040)")
            elif ticks.startswith(fence_marker[0]) and len(ticks) >= len(fence_marker) and not info:
                in_fence = False
                fence_marker = ""
            continue
        if in_fence:
            continue
        hm = HEADING_RE.match(line)
        if hm:
            level = len(hm.group(1))
            if prev_level and level > prev_level + 1:
                issues.append(f"{rel}:{lineno}: heading level jumped from H{prev_level} to H{level} (MD001)")
            prev_level = level

    if in_fence:
        issues.append(f"{rel}: unclosed fenced code block")
    return issues


def main() -> int:
    files = iter_markdown_files(ROOT)
    all_issues: list[str] = []
    for md in files:
        all_issues.extend(check_file(md))
    for issue in all_issues:
        print(f"markdownlint: {issue}", file=sys.stderr)
    if all_issues:
        return 1
    print(f"markdownlint: {len(files)} Markdown files clean")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
