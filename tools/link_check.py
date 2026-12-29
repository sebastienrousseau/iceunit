#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT
"""Verify internal relative links across Markdown files in the repository."""

from __future__ import annotations

import re
import sys
from pathlib import Path
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[1]
SKIP_PARTS = {".git", "node_modules", "build", "dist", "vendor", "cache"}
FENCED_CODE = re.compile(r"(?ms)^[ \t]*(```|~~~).*?^[ \t]*\1[ \t]*$")
INLINE_CODE = re.compile(r"`[^`\n]*`")
LINK_RE = re.compile(r"!?\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")
EXTERNAL_PREFIXES = ("http://", "https://", "mailto:", "tel:", "data:")


def resolve_doc_target(source: Path, target_str: str) -> bool:
    path_part = unquote(target_str.split("#", 1)[0]).strip()
    if not path_part:
        return True
    if path_part.startswith("/"):
        # VitePress docs-root absolute link (e.g. /guide/installation)
        docs_root = ROOT / "docs"
        rel = path_part.lstrip("/")
        candidates = [
            ROOT / rel,
            docs_root / rel,
            docs_root / f"{rel}.md",
            docs_root / rel / "index.md",
            docs_root / "public" / rel,
        ]
    else:
        base = source.parent
        candidates = [
            (base / path_part),
            (base / f"{path_part}.md"),
            (base / path_part / "index.md"),
        ]
    return any(c.exists() for c in candidates)


def check_links() -> list[str]:
    issues: list[str] = []
    for md in sorted(ROOT.rglob("*.md")):
        rel = md.relative_to(ROOT)
        if SKIP_PARTS & set(rel.parts):
            continue
        cleaned = INLINE_CODE.sub("", FENCED_CODE.sub("", md.read_text(encoding="utf-8")))
        for match in LINK_RE.finditer(cleaned):
            raw_url = match.group(1).strip("<>")
            if raw_url.startswith(EXTERNAL_PREFIXES) or raw_url.startswith("#"):
                continue
            if not resolve_doc_target(md, raw_url):
                issues.append(f"{rel.as_posix()}: broken link target '{raw_url}'")
    return issues


def main() -> int:
    issues = check_links()
    for issue in issues:
        print(f"link-check: {issue}", file=sys.stderr)
    if issues:
        return 1
    print("link-check: all internal Markdown links resolved")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
