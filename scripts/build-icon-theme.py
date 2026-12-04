#!/usr/bin/env python3
"""Build a freedesktop icon theme from IRIQODE's generated VS Code icon map."""

from __future__ import annotations

import json
import mimetypes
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


def main() -> None:
    if len(sys.argv) != 3:
        fail("usage: build-icon-theme.py IRIQODE_SOURCE_ROOT OUTPUT_ICON_THEME")

    source_root = Path(sys.argv[1]).resolve()
    output_root = Path(sys.argv[2]).resolve()
    theme_json_path = source_root / "themes" / "iriqode-file-icons.json"
    if not theme_json_path.is_file():
        fail(f"generated icon map not found: {theme_json_path}")

    theme = json.loads(theme_json_path.read_text(encoding="utf-8"))
    definitions = theme.get("iconDefinitions", {})
    if not definitions:
        fail("iconDefinitions is empty")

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

    def copy_alias(definition_id: str, destination: Path, seen: set[Path] | None = None) -> bool:
        if seen is not None and destination in seen:
            return True
        source = source_for(definition_id)
        if source is None:
            return False
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, destination)
        if seen is not None:
            seen.add(destination)
        return True

    shutil.rmtree(output_root, ignore_errors=True)
    (output_root / "scalable" / "places").mkdir(parents=True)
    (output_root / "scalable" / "mimetypes").mkdir(parents=True)
    (output_root / "256x256" / "apps").mkdir(parents=True)

    # Keep the source SVG catalogue intact inside the theme for provenance,
    # while publishing freedesktop names for file managers and GTK apps.
    source_assets = output_root / "source"
    shutil.copytree(source_root / "icons" / "files", source_assets / "files")
    shutil.copytree(source_root / "icons" / "build" / "main" / "folders", source_assets / "folders")

    places = output_root / "scalable" / "places"
    mimetypes_dir = output_root / "scalable" / "mimetypes"

    folder_aliases = 0
    folder_seen: set[Path] = set()
    defaults = (
        ("folder", "folder.svg"),
        ("folderExpanded", "folder-open.svg"),
        ("rootFolder", "folder-root.svg"),
        ("rootFolderExpanded", "folder-root-open.svg"),
    )
    for definition_id, filename in defaults:
        if copy_alias(theme.get(definition_id, ""), places / filename):
            folder_aliases += 1

    # The global folder aliases are also referenced by many file-manager icon
    # names; include the conventional freedesktop directory aliases.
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
        if copy_alias(definition_id, places / f"folder-{slug}.svg", folder_seen):
            folder_aliases += 1

    for folder_name, definition_id in theme.get("folderNamesExpanded", {}).items():
        slug = safe_icon_name(folder_name)
        if copy_alias(definition_id, places / f"folder-{slug}-open.svg", folder_seen):
            folder_aliases += 1

    # Export one MIME icon for every extension in the IRIQODE file-icon map.
    # Python's system MIME database supplies canonical names; unknown extensions
    # receive the freedesktop application-x-extension-* fallback name.
    mime_seen: set[Path] = set()
    extension_mappings = theme.get("fileExtensions", {})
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
    for extension, definition_id in extension_mappings.items():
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
            if copy_alias(definition_id, destination, mime_seen):
                mime_aliases += 1

    # Generic file fallback.
    copy_alias(theme.get("file", ""), mimetypes_dir / "application-octet-stream.svg")

    app_icon = source_root / "assets" / "iriqode-icon.png"
    if not app_icon.is_file():
        fail("the IRIQODE application PNG was not generated")
    shutil.copyfile(app_icon, output_root / "256x256" / "apps" / "iriqode.png")

    nacre_license = source_root / "vendor" / "nacre-icons" / "LICENSE.txt"
    if nacre_license.is_file():
        shutil.copyfile(nacre_license, output_root / "THIRD-PARTY-LICENSE-NACRE.txt")
    else:
        fail("Nacre LICENSE.txt is missing; refusing to ship unlicensed copied artwork")

    (output_root / "README.txt").write_text(
        "IRIQODE icon theme\n"
        "==================\n\n"
        "Folder, file-type and application artwork is sourced from the IRIQODE "
        "Visual Studio Code repository and its pinned Nacre icon submodule.\n"
        "Nacre icon artwork is distributed under the MIT License. The original "
        "copyright and license are in THIRD-PARTY-LICENSE-NACRE.txt.\n",
        encoding="utf-8",
    )

    (output_root / "index.theme").write_text(
        "[Icon Theme]\n"
        "Name=IRIQODE\n"
        "Comment=IRIQODE file, folder and application artwork\n"
        "Inherits=Adwaita,hicolor\n"
        "Directories=256x256/apps,scalable/places,scalable/mimetypes\n\n"
        "[256x256/apps]\n"
        "Size=256\n"
        "Type=Fixed\n"
        "Context=Applications\n\n"
        "[scalable/places]\n"
        "Size=48\n"
        "MinSize=16\n"
        "MaxSize=256\n"
        "Type=Scalable\n"
        "Context=Places\n\n"
        "[scalable/mimetypes]\n"
        "Size=48\n"
        "MinSize=16\n"
        "MaxSize=256\n"
        "Type=Scalable\n"
        "Context=MimeTypes\n",
        encoding="utf-8",
    )

    if mime_aliases < 100:
        fail(f"only {mime_aliases} MIME aliases were created; expected a complete mapping")
    if folder_aliases < 20:
        fail(f"only {folder_aliases} folder aliases were created; expected folder variants")

    print(
        f"Prepared IRIQODE icon theme: {folder_aliases} folder aliases, "
        f"{mime_aliases} MIME aliases, and the original app icon."
    )


if __name__ == "__main__":
    main()
