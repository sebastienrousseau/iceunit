#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT
"""Verify docs/IMPLEMENTATION-PLAN.md against IMPLEMENTATION-PLAN-TEMPLATE.md."""

from __future__ import annotations

import re
import sys
from datetime import UTC, datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PLAN_PATH = ROOT / "docs" / "IMPLEMENTATION-PLAN.md"

PLAN_SECTIONS = (
    "Status",
    "Decisions",
    "Snapshot",
    "Commercial Lens",
    "Scored Audit",
    "Findings",
    "The Plan",
    "Risks and Trade-offs",
    "Not to Build",
    "Definition of Done",
    "Method and Evidence",
    "Family Members",
    "Sources",
    "Plan History",
)
EXPECTED = tuple(f"{i}. {name}" for i, name in enumerate(PLAN_SECTIONS, 1))
HTML_COMMENT = re.compile(r"(?s)<!--.*?-->")
H1 = re.compile(r"(?m)^# (.+?)\s*$")
H2 = re.compile(r"(?m)^## (.+?)\s*$")
NUMBERED = re.compile(r"^\d+\. ")
AS_OF = re.compile(r"(?m)^\|\s*As of\s*\|\s*([^|]*?)\s*\|")


def check_plan(path: Path) -> list[str]:
    if not path.is_file():
        return ["docs/IMPLEMENTATION-PLAN.md is missing"]
    raw = path.read_text(encoding="utf-8")
    issues: list[str] = []
    if "\u2014" in raw:
        issues.append("plan contains forbidden em dash (U+2014)")

    text = HTML_COMMENT.sub("", raw)
    title = H1.search(text)
    expected_title = f"{ROOT.name} - Plan"
    if not title or title.group(1) != expected_title:
        issues.append(f"H1 title must be '# {expected_title}'")

    match = AS_OF.search(text)
    if not match:
        issues.append("missing '| As of | YYYY-MM-DD |' row in section 1")
    else:
        try:
            datetime.fromisoformat(match.group(1).strip())
        except ValueError:
            issues.append(f"invalid ISO 8601 date in As of row: {match.group(1)!r}")

    parts = H2.split(text)
    sections = dict(zip(parts[1::2], (p.strip() for p in parts[2::2]), strict=True))
    numbered = [h for h in sections if NUMBERED.match(h)]
    missing = [f"missing section: ## {h}" for h in EXPECTED if h not in sections]
    issues += missing
    if not missing and tuple(numbered) != EXPECTED:
        issues.append("numbered H2 sections are out of template order (1..14)")

    for idx, heading in enumerate(EXPECTED, 1):
        body = sections.get(heading, "")
        non_empty = [ln for ln in body.splitlines() if ln.strip()]
        if len(non_empty) <= 1 and "This section does not apply:" not in body:
            issues.append(f"section {idx} ({heading}) must have multi-line substance or 'This section does not apply:'")
    return issues


def main() -> int:
    _ = datetime.now(UTC)
    issues = check_plan(PLAN_PATH)
    for issue in issues:
        print(f"PLAN: {issue}", file=sys.stderr)
    if issues:
        return 1
    print("PLAN: passes IMPLEMENTATION-PLAN-TEMPLATE.md check")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
