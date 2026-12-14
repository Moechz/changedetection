#!/usr/bin/env python3
"""Render the public GitHub Pages copies of PRIVACY.md and NOTICE.md.

Why: the App Center review requires the privacy policy to be reachable on a
public rendered page (C3/C5). Linking to github.com/.../blob/... is rejected as a
source-browsing page, so docs/privacy.md and docs/notices.md are generated from
the repository-root files and published by GitHub Pages. Generating them keeps a
single source of truth: edit PRIVACY.md / NOTICE.md, then build.

Usage: python3 scripts/sync-docs.py [--check]
"""
from __future__ import annotations

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"

PAGES = {
    "PRIVACY.md": ("privacy.md", "Privacy policy — ChangeDetection.io Monitor"),
    "NOTICE.md": ("notices.md", "Third-party notices — ChangeDetection.io Monitor"),
}

BLOB_LINK = re.compile(r"github\.com/[^\s)<>\"']+/(blob|tree|raw)/")


def render(source: pathlib.Path, title: str) -> str:
    body = source.read_text(encoding="utf-8").rstrip() + "\n"
    return f"---\ntitle: {title}\n---\n\n{body}"


def main() -> int:
    check = "--check" in sys.argv
    dirty = []
    for src_name, (dest_name, title) in PAGES.items():
        rendered = render(ROOT / src_name, title)
        dest = DOCS / dest_name
        if check:
            if not dest.exists() or dest.read_text(encoding="utf-8") != rendered:
                dirty.append(dest_name)
        else:
            dest.write_text(rendered, encoding="utf-8")
            print(f"   rendered docs/{dest_name} from {src_name}")

    index = (DOCS / "index.md").read_text(encoding="utf-8")
    problems = []
    for name, text in (("docs/index.md", index),
                       ("docs/privacy.md", render(ROOT / "PRIVACY.md", PAGES["PRIVACY.md"][1])),
                       ("docs/notices.md", render(ROOT / "NOTICE.md", PAGES["NOTICE.md"][1]))):
        m = BLOB_LINK.search(text)
        if m:
            problems.append(f"{name} links to a source-browsing page: {m.group(0)}")
    for needle in ("privacy.html", "notices.html"):
        if needle not in index:
            problems.append(f"docs/index.md does not link {needle}")
    if "https://moechz.github.io/changedetection/privacy.html" not in (ROOT / "PRIVACY.md").read_text(encoding="utf-8"):
        problems.append("PRIVACY.md is missing the public rendered-copy URL")

    if dirty:
        problems.append("rendered pages are stale (run scripts/sync-docs.py): " + ", ".join(dirty))
    if problems:
        print("DOCS CHECK FAIL:")
        for p in problems:
            print("  -", p)
        return 1
    print("docs check OK: privacy.html + notices.html are current and contain no blob/tree/raw links")
    return 0


if __name__ == "__main__":
    sys.exit(main())
