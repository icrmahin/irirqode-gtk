#!/usr/bin/env python3
"""Package the prebuilt WhiteSur Xcursor and scalable cursor assets as IRIQODE."""

from __future__ import annotations

import shutil
import sys
from pathlib import Path


def fail(message: str) -> None:
    raise SystemExit(f"IRIQODE cursor builder: {message}")


def main() -> None:
    if len(sys.argv) != 3:
        fail("usage: build-cursor-theme.py WHITESUR_CURSOR_SOURCE_ROOT OUTPUT_CURSOR_THEME")

    source_root = Path(sys.argv[1]).resolve()
    output_root = Path(sys.argv[2]).resolve()
    dist = source_root / "dist"
    index_source = dist / "index.theme"
    cursor_dir = dist / "cursors"
    license_source = source_root / "LICENSE"

    if not index_source.is_file() or not cursor_dir.is_dir() or not license_source.is_file():
        fail("WhiteSur Cursors must contain dist/index.theme, dist/cursors and LICENSE")
    if not (cursor_dir / "default").is_file() or not (cursor_dir / "pointer").is_file():
        fail("prebuilt WhiteSur Xcursor files are incomplete")

    shutil.rmtree(output_root, ignore_errors=True)
    shutil.copytree(dist, output_root, symlinks=True)

    index = index_source.read_text(encoding="utf-8")
    index = index.replace("Name=WhiteSur Cursors", "Name=IRIQODE-Cursors")
    if "Name=IRIQODE-Cursors" not in index:
        fail("unexpected WhiteSur cursor index format")
    (output_root / "index.theme").write_text(
        index.rstrip() + "\nComment=WhiteSur-inspired IRIQODE cursor theme\n",
        encoding="utf-8",
    )
    shutil.copyfile(license_source, output_root / "COPYING-WhiteSur-cursors")

    (output_root / "README.txt").write_text(
        "IRIQODE cursor theme\n"
        "====================\n\n"
        "Based on the prebuilt Xcursor and scalable cursor assets from WhiteSur Cursors.\n"
        "The original GPL-3.0 license is included as COPYING-WhiteSur-cursors.\n",
        encoding="utf-8",
    )

    cursor_count = sum(1 for item in (output_root / "cursors").iterdir() if item.is_file())
    if cursor_count < 40:
        fail(f"only {cursor_count} cursor aliases were packaged")
    print(f"Prepared IRIQODE cursor theme: {cursor_count} Xcursor aliases.")


if __name__ == "__main__":
    main()
