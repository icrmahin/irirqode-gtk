#!/usr/bin/env python3
"""Build a complete IRIQODE icon theme with IRIQODE artwork overlays."""

from __future__ import annotations

import json
import mimetypes
import os
import re
import shutil
import sys
from pathlib import Path


def fail(message: str) -> None:
    raise SystemExit(f"IRIQODE icon builder: {message}")


def safe_icon_name(value: str) -> str:
    value = value.strip().lower()
    value = re.sub(r"[^a-z0-9._+-]+", "-", value)
    value = re.sub(r"-{2,}", "-", value).strip("-")
    return value or "unknown"


def copy_tree(source: Path, destination: Path) -> None:
    if not source.is_dir():
        fail(f"required icon directory is missing: {source}")
    shutil.copytree(source, destination, dirs_exist_ok=True, symlinks=False)


def merge_whitesur_base(white_sur_root: Path, output_root: Path) -> None:
    source = white_sur_root / "src"
    index_source = source / "index.theme"
    license_source = white_sur_root / "COPYING"
    if not index_source.is_file() or not license_source.is_file():
        fail("WhiteSur icon source must contain src/index.theme and COPYING")

    # Match the upstream install script's complete default icon hierarchy.
    categories = (
        "actions", "animations", "apps", "categories", "devices",
        "emotes", "emblems", "mimes", "places", "preferences",
    )
    for category in categories:
        copy_tree(source / category, output_root / category)

    for status_size in ("16", "22", "24", "32", "symbolic"):
        copy_tree(source / "status" / status_size, output_root / "status" / status_size)

    # WhiteSur stores many compatibility names as symlinks in links/.
    # Resolve them while building so the installed IRIQODE theme is self-contained.
    link_categories = (*categories, "status")
    copied_links = 0
    skipped_links = []
    for category in link_categories:
        link_root = white_sur_root / "links" / category
        if not link_root.is_dir():
            continue
        for entry in link_root.rglob("*"):
            if entry.is_dir() and not entry.is_symlink():
                continue
            relative = entry.relative_to(link_root)
            destination = output_root / category / relative
            if entry.is_symlink():
                # These links are designed to be copied into the final theme
                # root, not followed inside WhiteSur's separate links/ folder.
                # Resolve the target relative to the destination icon directory.
                link_target = os.readlink(entry)
                target = (destination.parent / link_target).resolve()
                try:
                    target.relative_to(output_root)
                except ValueError:
                    skipped_links.append(str(entry.relative_to(white_sur_root)))
                    continue
                if not target.is_file():
                    skipped_links.append(str(entry.relative_to(white_sur_root)))
                    continue
                destination.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(target, destination)
                copied_links += 1
            elif entry.is_file():
                destination.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(entry, destination)

    if skipped_links:
        (output_root / "SKIPPED-UPSTREAM-ALIASES.txt").write_text(
            "These dangling compatibility aliases were already unresolved in the pinned WhiteSur source tree.\n"
            "The actual application/action/device/status icon catalogue is installed independently.\n\n"
            + "\n".join(skipped_links) + "\n",
            encoding="utf-8",
        )

    index = index_source.read_text(encoding="utf-8")
    index = re.sub(r"(?m)^Name=.*$", "Name=IRIQODE", index, count=1)
    index = re.sub(
        r"(?m)^Comment=.*$",
        "Comment=IRIQODE complete desktop icon theme",
        index,
        count=1,
    )
    index = re.sub(r"(?m)^Inherits=.*$", "Inherits=Adwaita,hicolor", index, count=1)
    if not re.search(r"(?m)^Inherits=", index):
        index = index.replace("[Icon Theme]", "[Icon Theme]\nInherits=Adwaita,hicolor", 1)
    (output_root / "index.theme").write_text(index, encoding="utf-8")

    shutil.copyfile(license_source, output_root / "COPYING-WhiteSur-icon-theme")
    authors = white_sur_root / "AUTHORS"
    if authors.is_file():
        shutil.copyfile(authors, output_root / "AUTHORS-WhiteSur-icon-theme")

    app_count = sum(1 for p in (output_root / "apps").rglob("*") if p.is_file())
    total_count = sum(1 for p in output_root.rglob("*") if p.is_file())
    if app_count < 250:
        fail(f"only {app_count} application icon assets were merged; full icon pack expected")
    if total_count < 5000:
        fail(f"only {total_count} icon assets were merged; full icon pack expected")
    print(
        f"Merged WhiteSur base: {app_count} application icons, {copied_links} resolved aliases, "
        f"{len(skipped_links)} dangling upstream aliases skipped, {total_count} files."
    )


def main() -> None:
    if len(sys.argv) != 4:
        fail("usage: build-icon-theme.py IRIQODE_SOURCE_ROOT OUTPUT_ICON_THEME WHITESUR_ICON_SOURCE_ROOT")

    source_root = Path(sys.argv[1]).resolve()
    output_root = Path(sys.argv[2]).resolve()
    white_sur_root = Path(sys.argv[3]).resolve()
    theme_json_path = source_root / "themes" / "iriqode-file-icons.json"
    if not theme_json_path.is_file():
        fail(f"generated IRIQODE icon map not found: {theme_json_path}")

    theme = json.loads(theme_json_path.read_text(encoding="utf-8"))
    definitions = theme.get("iconDefinitions", {})
    if not definitions:
        fail("IRIQODE iconDefinitions is empty")

    theme_dir = theme_json_path.parent

    def source_for(definition_id: str) -> Path | None:
        definition = definitions.get(definition_id, {})
        relative = definition.get("iconPath")
        if not relative:
            return None
        path = (theme_dir / relative).resolve()
        try:
            path.relative_to(source_root)
        except ValueError:
            fail(f"icon path escapes IRIQODE source tree: {relative}")
        if not path.is_file():
            fail(f"missing SVG for {definition_id}: {path}")
        return path

    def copy_alias(definition_id: str, destination: Path) -> bool:
        source = source_for(definition_id)
        if source is None:
            return False
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, destination)
        return True

    shutil.rmtree(output_root, ignore_errors=True)
    output_root.mkdir(parents=True, exist_ok=True)
    merge_whitesur_base(white_sur_root, output_root)

    places = output_root / "places" / "scalable"
    mimetypes_dir = output_root / "mimes" / "scalable"
    apps_dir = output_root / "apps" / "scalable"

    folder_aliases = 0
    defaults = (
        ("folder", "folder.svg"),
        ("folderExpanded", "folder-open.svg"),
        ("rootFolder", "folder-root.svg"),
        ("rootFolderExpanded", "folder-root-open.svg"),
    )
    for definition_id, filename in defaults:
        if copy_alias(theme.get(definition_id, ""), places / filename):
            folder_aliases += 1

    copy_alias(theme.get("folder", ""), places / "inode-directory.svg")
    copy_alias(theme.get("folderExpanded", ""), places / "inode-directory-open.svg")
    copy_alias(theme.get("rootFolder", ""), places / "user-home.svg")
    copy_alias(theme.get("folder", ""), places / "folder-symbolic.svg")
    copy_alias(theme.get("folderExpanded", ""), places / "folder-open-symbolic.svg")
    copy_alias(theme.get("rootFolder", ""), places / "user-home-symbolic.svg")

    folder_map = theme.get("folderNames", {})
    folder_name_by_key = {name.lower(): icon_id for name, icon_id in folder_map.items()}
    standard_folders = {
        "folder-desktop": "folder",
        "folder-documents": "docs",
        "folder-download": "assets",
        "folder-music": "assets",
        "folder-pictures": "images",
        "folder-videos": "images",
        "folder-publicshare": "public",
        "folder-templates": "components",
        "folder-remote": "server",
        "folder-recent": "folder",
        "folder-saved-search": "folder",
    }
    for alias, folder_key in standard_folders.items():
        definition_id = theme.get("folder", "") if folder_key == "folder" else folder_name_by_key.get(folder_key)
        if definition_id:
            copy_alias(definition_id, places / f"{alias}.svg")

    for folder_name, definition_id in folder_map.items():
        slug = safe_icon_name(folder_name)
        if copy_alias(definition_id, places / f"folder-{slug}.svg"):
            folder_aliases += 1

    for folder_name, definition_id in theme.get("folderNamesExpanded", {}).items():
        slug = safe_icon_name(folder_name)
        if copy_alias(definition_id, places / f"folder-{slug}-open.svg"):
            folder_aliases += 1

    # The IRIQODE extension's mapping is also exported using canonical MIME names.
    mime_aliases = 0
    mime_overrides = {
        "js": ("text/javascript", "application/javascript"),
        "mjs": ("text/javascript", "application/javascript"),
        "cjs": ("text/javascript", "application/javascript"),
        "jsx": ("text/javascript", "application/javascript"),
        "ts": ("application/typescript", "text/x-typescript"),
        "tsx": ("application/typescript", "text/x-typescript"),
        "py": ("text/x-python",),
        "html": ("text/html",),
        "css": ("text/css",),
        "json": ("application/json",),
        "md": ("text/markdown",),
        "svg": ("image/svg+xml",),
    }
    for extension, definition_id in theme.get("fileExtensions", {}).items():
        ext = safe_icon_name(str(extension).lstrip("."))
        if not ext or ext == "unknown":
            continue
        mime, _encoding = mimetypes.guess_type(f"file.{ext}", strict=False)
        mime_names = list(mime_overrides.get(ext, ()))
        if not mime_names and mime:
            mime_names.append(mime)
        if not mime_names:
            mime_names.append(f"application/x-extension-{ext}")
        for mime_name in mime_names:
            destination = mimetypes_dir / f"{safe_icon_name(mime_name.replace('/', '-'))}.svg"
            if copy_alias(definition_id, destination):
                mime_aliases += 1

    copy_alias(theme.get("file", ""), mimetypes_dir / "application-octet-stream.svg")

    app_icon = source_root / "assets" / "iriqode-icon.png"
    if not app_icon.is_file():
        fail("the IRIQODE application PNG was not generated")
    shutil.copyfile(app_icon, apps_dir / "iriqode.png")

    upstream_license = source_root / "vendor" / "iriqode-icons" / "LICENSE.txt"
    if not upstream_license.is_file():
        fail("the IRIQODE icon artwork license is missing")
    shutil.copyfile(upstream_license, output_root / "THIRD-PARTY-LICENSE-IRIQODE-ICONS.txt")

    (output_root / "README.txt").write_text(
        "IRIQODE complete desktop icon theme\n"
        "====================================\n\n"
        "The application/action/device/status icon catalogue is based on WhiteSur Icon Theme.\n"
        "IRIQODE folder and file/MIME artwork is overlaid from the IRIQODE VS Code icon map.\n"
        "WhiteSur Icon Theme is GPL-3.0; its COPYING file is included.\n"
        "The original IRIQODE icon artwork license is included separately.\n"
        "Unreplaced icons inherit from Adwaita and hicolor.\n",
        encoding="utf-8",
    )

    if mime_aliases < 100:
        fail(f"only {mime_aliases} IRIQODE MIME aliases were created; expected a complete mapping")
    if folder_aliases < 20:
        fail(f"only {folder_aliases} IRIQODE folder aliases were created; expected folder variants")

    print(
        f"Prepared full IRIQODE icon theme: {folder_aliases} folder aliases, "
        f"{mime_aliases} file/MIME aliases, and {app_icon.name}."
    )


if __name__ == "__main__":
    main()
