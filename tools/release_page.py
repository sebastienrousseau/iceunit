#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT
"""Compose and validate GitHub Release pages per REPO-STANDARD.md section 4."""

from __future__ import annotations

import argparse
import hashlib
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HIGHLIGHTS_HEADER = "## Highlights ⭐️"
FULL_CHANGELOG = "**Full Changelog**"


def release_title(name: str, tag: str) -> str:
    clean = tag.rsplit("/", 1)[-1].lstrip("v")
    return f"{name} {clean}"


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def split_generated(generated: str) -> tuple[str, str]:
    kept: list[str] = []
    full = ""
    blank = True
    for raw in generated.replace("\r\n", "\n").split("\n"):
        line = raw.rstrip(" \t")
        if line.startswith(FULL_CHANGELOG):
            full = line
        elif line == "" and blank:
            continue
        else:
            kept.append(line)
            blank = line == ""
    return "\n".join(kept).strip(), full


def compose_body(highlights: str, generated: str, assets: list[Path]) -> str:
    if "\u2014" in highlights:
        raise ValueError("highlights file contains forbidden em dash (U+2014)")
    idx = highlights.find(HIGHLIGHTS_HEADER)
    if idx < 0:
        raise ValueError(f"highlights file missing '{HIGHLIGHTS_HEADER}'")
    changes, full = split_generated(generated)
    if not full:
        raise ValueError(f"generated notes missing '{FULL_CHANGELOG}'")

    checksum_lines = ["SHA-256 of every asset attached to this release:", "", "```text"]
    for asset in sorted(assets, key=lambda p: p.name):
        checksum_lines.append(f"{sha256_file(asset)}  {asset.name}")
    checksum_lines.append("```")

    parts = [highlights[idx:].strip()]
    if changes:
        parts.append(changes)
    parts.append("## Checksums\n\n" + "\n".join(checksum_lines))
    parts.append(full)
    return "\n\n".join(parts) + "\n"


def fetch_generated_notes(repo: str, tag: str, target: str) -> str:
    cmd = ["gh", "api", f"repos/{repo}/releases/generate-notes", "-f", f"tag_name={tag}"]
    if target:
        cmd += ["-f", f"target_commitish={target}"]
    cmd += ["--jq", ".body"]
    return subprocess.check_output(cmd, text=True)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--name", default="iceunit")
    parser.add_argument("--repo", default="sebastienrousseau/iceunit")
    parser.add_argument("--tag", required=True)
    parser.add_argument("--target", default="")
    parser.add_argument("--highlights", type=Path, default=None)
    parser.add_argument("--generated-file", type=Path, default=None)
    parser.add_argument("--output", type=Path, default=None)
    parser.add_argument("assets", nargs="*", type=Path)
    args = parser.parse_args()

    hl_path = args.highlights or (ROOT / "docs" / "releases" / f"{args.tag}.md")
    highlights = hl_path.read_text(encoding="utf-8")
    if args.generated_file:
        generated = args.generated_file.read_text(encoding="utf-8")
    else:
        generated = fetch_generated_notes(args.repo, args.tag, args.target)

    title = release_title(args.name, args.tag)
    if title.split()[-1].startswith("v") or "\u2014" in title:
        print(f"invalid release title: {title}", file=sys.stderr)
        return 1

    body = compose_body(highlights, generated, args.assets)
    if args.output:
        args.output.write_text(body, encoding="utf-8")
    else:
        print(f"Title: {title}", file=sys.stderr)
        sys.stdout.write(body)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
