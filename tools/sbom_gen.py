#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT
"""Generate a deterministic CycloneDX 1.5 JSON SBOM from installer/go.mod."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REQ_LINE = re.compile(r"^\s*([A-Za-z0-9._/-]+)\s+(v[0-9A-Za-z.+_-]+)(?:\s+//\s*indirect)?\s*$")


def parse_go_mod(path: Path) -> tuple[str, str, list[tuple[str, str, bool]]]:
    module_name = "github.com/sebastienrousseau/iceunit/installer"
    go_ver = "1.25.0"
    deps: list[tuple[str, str, bool]] = []
    in_req = False
    for line in path.read_text(encoding="utf-8").splitlines():
        stripped = line.strip()
        if stripped.startswith("module "):
            module_name = stripped.split()[1]
        elif stripped.startswith("go "):
            go_ver = stripped.split()[1]
        elif stripped.startswith("require ("):
            in_req = True
        elif in_req and stripped == ")":
            in_req = False
        elif in_req or stripped.startswith("require "):
            candidate = stripped.removeprefix("require ").strip()
            m = REQ_LINE.match(candidate)
            if m:
                deps.append((m.group(1), m.group(2), "// indirect" in stripped))
    return module_name, go_ver, deps


def build_sbom(version: str) -> dict[str, object]:
    module_name, go_ver, deps = parse_go_mod(ROOT / "installer" / "go.mod")
    components: list[dict[str, object]] = [
        {
            "type": "framework",
            "name": "golang",
            "version": go_ver,
            "purl": f"pkg:generic/golang@{go_ver}",
        }
    ]
    for name, ver, indirect in sorted(deps):
        clean_ver = ver.lstrip("v")
        components.append(
            {
                "type": "library",
                "name": name,
                "version": ver,
                "scope": "optional" if indirect else "required",
                "purl": f"pkg:golang/{name}@{clean_ver}",
            }
        )
    return {
        "bomFormat": "CycloneDX",
        "specVersion": "1.5",
        "version": 1,
        "metadata": {
            "component": {
                "type": "application",
                "name": "iceunit",
                "group": module_name,
                "version": version,
                "licenses": [{"expression": "Apache-2.0 OR MIT"}],
                "purl": f"pkg:github/sebastienrousseau/iceunit@{version}",
            }
        },
        "components": components,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--version", default="0.0.4")
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    sbom = build_sbom(args.version.lstrip("v"))
    args.output.write_text(json.dumps(sbom, indent=2) + "\n", encoding="utf-8")
    print(f"SBOM written to {args.output} ({len(sbom['components'])} components)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
