#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT
"""Verify README.md against the canonical sebastienrousseau/standards template."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

README_HEADINGS = [
    "Contents",
    "Install",
    "Requirements",
    "Quick Start",
    "The {project} ecosystem",
    "Capabilities at a glance",
    "Ecosystem comparison",
    "Benchmarks",
    "Features",
    "Configuration",
    "Examples",
    "When not to use {project}",
    "Development",
    "Security",
    "Documentation",
    "Stability guarantees",
    "License",
]

README_STRUCTURE = [
    "<!-- SPDX-License-Identifier:",
    '<p align="center">',
    '<h1 align="center">',
    "ossf-scorecard",
]

UNRESOLVED_TOKEN = re.compile(r"\{\{\s*[A-Z][A-Z0-9_]*\s*\}\}")
FENCED_CODE = re.compile(r"(?ms)^[ \t]*(```|~~~).*?^[ \t]*\1[ \t]*$")
INLINE_CODE = re.compile(r"`[^`\n]*`")
PROJECT_H1 = re.compile(r'<h1 align="center">([^<]+)</h1>')


def strip_code(text: str) -> str:
    return INLINE_CODE.sub("", FENCED_CODE.sub("", text))


def check_readme(path: Path) -> list[str]:
    if not path.is_file():
        return ["README.md is missing"]
    text = path.read_text(encoding="utf-8")
    if UNRESOLVED_TOKEN.search(strip_code(text)):
        return ["unresolved {{UPPER_SNAKE_CASE}} template variables present"]
    h1 = PROJECT_H1.search(text)
    if not h1:
        return ['missing centered project heading (<h1 align="center">...)']

    project = h1.group(1).strip()
    actual = re.findall(r"(?m)^## ([^\n]+)$", text)
    required = [h.format(project=project) for h in README_HEADINGS]
    issues: list[str] = []
    if actual != required:
        issues += [f"missing heading: {h}" for h in required if h not in actual]
        issues += [f"unexpected heading: {h}" for h in actual if h not in required]
        if not issues:
            issues.append("required H2 headings are out of order")

    issues += [f"missing structure: {sig}" for sig in README_STRUCTURE if sig not in text]
    low = text.lower()
    if not any(term in low for term in ("msrv by", "minimum toolchain", "toolchain policy")) or "|" not in text:
        issues.append("missing minimum toolchain policy table")
    return issues


def main() -> int:
    issues = check_readme(ROOT / "README.md")
    for issue in issues:
        print(f"README: {issue}", file=sys.stderr)
    if issues:
        return 1
    print("README: passes sebastienrousseau/standards template check")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
