#!/usr/bin/env python3
"""Build the IRIQODE desktop icon theme from original app glyphs and IRIQODE file art."""

from __future__ import annotations

import json
import mimetypes
import re
import shutil
import sys
from pathlib import Path

INK = "#E8E7E4"
MUTED = "#A8A6A1"
CORAL = "#FF806B"

# Original line-art glyphs: no branded logos, macOS-style tiles, gradients or copied artwork.
GLYPHS = {
    "browser": '<circle cx="24" cy="24" r="15"/><path d="M9 24h30M24 9c5 5 7 10 7 15s-2 10-7 15c-5-5-7-10-7-15s2-10 7-15zM12 15h24M12 33h24"/>',
    "terminal": '<path d="m10 15 10 9-10 9M25 33h13"/>',
    "settings": '<circle cx="24" cy="24" r="5"/><path d="M24 7v6m0 22v6M7 24h6m22 0h6M12 12l4 4m16 16 4 4m0-24-4 4m-16 16-4 4"/>',
    "software": '<rect x="9" y="9" width="12" height="12" rx="2"/><rect x="27" y="9" width="12" height="12" rx="2"/><rect x="9" y="27" width="12" height="12" rx="2"/><path d="M27 33h12M33 27v12"/>',
    "editor": '<path d="m17 14-10 10 10 10M31 14l10 10-10 10M27 10l-6 28"/>',
    "calculator": '<rect x="11" y="7" width="26" height="34" rx="3"/><path d="M16 13h16v7H16zM17 27h2m5 0h2m5 0h2M17 34h2m5 0h2m5 0h2"/>',
    "calendar": '<rect x="8" y="11" width="32" height="29" rx="3"/><path d="M15 7v8m18-8v8M8 19h32M16 26h4m8 0h4m-16 7h4m8 0h4"/>',
    "clock": '<circle cx="24" cy="24" r="16"/><path d="M24 14v11l8 5"/>',
    "music": '<path d="M10 29V14l27-6v22M10 29c0-3 4-5 8-4s6 5 3 8-11 4-11-4zm27-7c0-3 4-5 8-4s6 5 3 8-11 4-11-4z"/>',
    "photos": '<circle cx="24" cy="24" r="15"/><circle cx="24" cy="24" r="5"/><path d="m24 9 5 10m10 5-10 5m-5 10-5-10M9 24l10-5"/>',
    "video": '<rect x="7" y="13" width="25" height="22" rx="3"/><path d="m32 20 9-5v18l-9-5z"/>',
    "network": '<circle cx="24" cy="11" r="4"/><circle cx="11" cy="35" r="4"/><circle cx="37" cy="35" r="4"/><path d="m22 15-9 16m13-16 9 16M15 35h18"/>',
    "display": '<rect x="6" y="9" width="36" height="25" rx="3"/><path d="M24 34v7m-9 0h18"/>',
    "notes": '<path d="M13 7h17l7 7v27H13zM30 7v8h7M19 23h12m-12 7h12m-12 7h8"/>',
    "mail": '<rect x="7" y="12" width="34" height="25" rx="3"/><path d="m8 15 16 13 16-13"/>',
    "maps": '<path d="M24 41s13-13 13-23a13 13 0 1 0-26 0c0 10 13 23 13 23z"/><circle cx="24" cy="18" r="4"/>',
    "monitor": '<rect x="7" y="8" width="34" height="31" rx="3"/><path d="M12 29h5l4-10 6 13 4-8h5"/>',
    "extensions": '<path d="M8 8h12v7a4 4 0 1 0 8 0V8h12v12h-7a4 4 0 1 0 0 8h7v12H28v-7a4 4 0 1 0-8 0v7H8V28h7a4 4 0 1 0 0-8H8z"/>',
    "camera": '<path d="M7 17h8l3-5h12l3 5h8v22H7z"/><circle cx="24" cy="27" r="7"/>',
    "people": '<circle cx="18" cy="17" r="6"/><circle cx="33" cy="19" r="4"/><path d="M6 39c0-7 5-11 12-11s12 4 12 11m-1-9c7-2 13 2 13 9"/>',
    "disk": '<ellipse cx="24" cy="11" rx="15" ry="5"/><path d="M9 11v25c0 3 7 5 15 5s15-2 15-5V11M9 23c0 3 7 5 15 5s15-2 15-5"/>',
    "logs": '<path d="M10 12h28M10 20h28M10 28h28M10 36h18"/><circle cx="6" cy="12" r="1"/><circle cx="6" cy="20" r="1"/><circle cx="6" cy="28" r="1"/>',
    "weather": '<path d="M13 33h22a8 8 0 0 0 0-16 12 12 0 0 0-23-2 9 9 0 0 0 1 18z"/>',
    "security": '<path d="M24 6 39 12v11c0 10-7 16-15 20C16 39 9 33 9 23V12z"/><path d="m17 24 5 5 10-11"/>',
    "archive": '<rect x="8" y="11" width="32" height="28" rx="3"/><path d="M8 18h32M20 25h8"/>',
    "document": '<path d="M12 7h17l7 7v27H12zM29 7v8h7M18 23h12m-12 7h12m-12 7h8"/>',
}
APP_ALIASES = {
    "browser": ["org.mozilla.firefox","firefox","firefox-esr","chromium","chromium-browser","google-chrome","google-chrome-stable","org.gnome.Epiphany","epiphany"],
    "terminal": ["org.gnome.Terminal","gnome-terminal","org.gnome.Console","kgx","konsole","org.kde.konsole","xterm","kitty","alacritty","wezterm"],
    "settings": ["org.gnome.Settings","gnome-control-center","systemsettings","org.kde.systemsettings"],
    "software": ["org.gnome.Software","gnome-software","pamac-manager","org.kde.discover","discover"],
    "editor": ["code","code-oss","codium","com.visualstudio.code","sublime_text","gedit","org.gnome.TextEditor","mousepad","kate","org.kde.kate"],
    "calculator": ["org.gnome.Calculator","gnome-calculator","kcalc"],
    "calendar": ["org.gnome.Calendar","gnome-calendar","org.kde.korganizer"],
    "clock": ["org.gnome.clocks","gnome-clocks"],
    "music": ["org.gnome.Music","gnome-music","rhythmbox","org.kde.elisa"],
    "photos": ["org.gnome.Photos","gnome-photos","org.gnome.Loupe","loupe","eog","org.gnome.eog"],
    "video": ["org.gnome.Totem","totem","org.gnome.Decibels","vlc","mpv"],
    "network": ["nm-connection-editor","org.gnome.NetworkDisplays","org.gnome.Connections"],
    "display": ["org.gnome.Nautilus","org.gnome.Files","nautilus","thunar","org.kde.dolphin"],
    "notes": ["org.gnome.Notes","bijiben","org.gnome.TextEditor","obsidian","notion"],
    "mail": ["org.gnome.Geary","geary","thunderbird","org.mozilla.Thunderbird"],
    "maps": ["org.gnome.Maps","gnome-maps"],
    "monitor": ["org.gnome.SystemMonitor","gnome-system-monitor","org.kde.plasma-systemmonitor"],
    "extensions": ["org.gnome.Extensions","gnome-extensions-app","org.gnome.tweaks","gnome-tweaks"],
    "camera": ["org.gnome.Snapshot","snapshot","cheese","org.gnome.Cheese"],
    "people": ["org.gnome.Contacts","gnome-contacts"],
    "disk": ["org.gnome.DiskUtility","gnome-disks","org.kde.partitionmanager"],
    "logs": ["org.gnome.Logs","gnome-logs","org.kde.ksystemlog"],
    "weather": ["org.gnome.Weather","gnome-weather"],
    "security": ["org.gnome.seahorse.Application","seahorse","org.gnome.PasswordSafe"],
    "archive": ["org.gnome.FileRoller","file-roller","org.gnome.ArchiveManager","ark"],
    "document": ["org.libreoffice.LibreOffice","libreoffice-startcenter","writer","org.gnome.Evince","evince","org.kde.okular"],
}

def fail(message: str) -> None:
    raise SystemExit("IRIQODE icon builder: " + message)

def safe_name(value: str) -> str:
    return re.sub(r"[^a-z0-9._+-]+", "-", value.strip().lower()).strip("-") or "unknown"

def safe_app_name(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9._+-]+", "-", value.strip()).strip("-") or "unknown"

def write_app_icon(path: Path, glyph: str) -> None:
    body = GLYPHS[glyph]
    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
  <g fill="none" stroke="{INK}" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round">{body}</g>
  <circle cx="39" cy="39" r="2" fill="{CORAL}"/>
</svg>
'''
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(svg, encoding="utf-8")

def main() -> None:
    if len(sys.argv) != 3:
        fail("usage: build-icon-theme.py IRIQODE_SOURCE_ROOT OUTPUT_ICON_THEME")
    source_root, output_root = map(lambda p: Path(p).resolve(), sys.argv[1:])
    map_path = source_root / "themes" / "iriqode-file-icons.json"
    if not map_path.is_file():
        fail("IRIQODE file icon map not found: " + str(map_path))
    theme = json.loads(map_path.read_text(encoding="utf-8"))
    definitions = theme.get("iconDefinitions", {})
    if not definitions:
        fail("IRIQODE iconDefinitions is empty")
    theme_dir = map_path.parent

    def copy_definition(icon_id: str, target: Path) -> bool:
        source = definitions.get(icon_id, {}).get("iconPath")
        if not source:
            return False
        path = (theme_dir / source).resolve()
        try:
            path.relative_to(source_root)
        except ValueError:
            fail("icon path escapes source tree: " + source)
        if not path.is_file():
            fail("missing IRIQODE SVG: " + str(path))
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(path, target)
        return True

    shutil.rmtree(output_root, ignore_errors=True)
    apps = output_root / "apps" / "scalable"
    places = output_root / "places" / "scalable"
    mimes = output_root / "mimes" / "scalable"

    # Preserve the existing IRIQODE folder and file/MIME artwork without modification.
    folder_count = 0
    for key, filename in (("folder","folder.svg"),("folderExpanded","folder-open.svg"),("rootFolder","folder-root.svg"),("rootFolderExpanded","folder-root-open.svg")):
        folder_count += copy_definition(theme.get(key, ""), places / filename)
    copy_definition(theme.get("folder",""), places / "inode-directory.svg")
    copy_definition(theme.get("folderExpanded",""), places / "inode-directory-open.svg")
    copy_definition(theme.get("rootFolder",""), places / "user-home.svg")
    copy_definition(theme.get("folder",""), places / "folder-symbolic.svg")
    copy_definition(theme.get("folderExpanded",""), places / "folder-open-symbolic.svg")
    copy_definition(theme.get("rootFolder",""), places / "user-home-symbolic.svg")

    folder_map = theme.get("folderNames", {})
    by_key = {name.lower(): icon_id for name, icon_id in folder_map.items()}
    aliases = {"folder-desktop":"folder","folder-documents":"docs","folder-download":"assets","folder-music":"assets","folder-pictures":"images","folder-videos":"images","folder-publicshare":"public","folder-templates":"components","folder-remote":"server","folder-recent":"folder","folder-saved-search":"folder"}
    for alias, key in aliases.items():
        icon_id = theme.get("folder","") if key == "folder" else by_key.get(key)
        if icon_id:
            folder_count += copy_definition(icon_id, places / (alias + ".svg"))
    for name, icon_id in folder_map.items():
        folder_count += copy_definition(icon_id, places / ("folder-" + safe_name(name) + ".svg"))
    for name, icon_id in theme.get("folderNamesExpanded", {}).items():
        folder_count += copy_definition(icon_id, places / ("folder-" + safe_name(name) + "-open.svg"))

    mime_count = 0
    overrides = {"js":("text/javascript","application/javascript"),"mjs":("text/javascript","application/javascript"),"cjs":("text/javascript","application/javascript"),"jsx":("text/javascript","application/javascript"),"ts":("application/typescript","text/x-typescript"),"tsx":("application/typescript","text/x-typescript"),"py":("text/x-python",),"html":("text/html",),"css":("text/css",),"json":("application/json",),"md":("text/markdown",),"svg":("image/svg+xml",)}
    for ext, icon_id in theme.get("fileExtensions", {}).items():
        ext = safe_name(str(ext).lstrip("."))
        mime, _ = mimetypes.guess_type("file." + ext, strict=False)
        names = overrides.get(ext, (mime,) if mime else ("application/x-extension-" + ext,))
        for name in names:
            mime_count += copy_definition(icon_id, mimes / (safe_name(name.replace("/","-")) + ".svg"))
    copy_definition(theme.get("file",""), mimes / "application-octet-stream.svg")

    app_count = 0
    for glyph, names in APP_ALIASES.items():
        for name in names:
            write_app_icon(apps / (safe_app_name(name) + ".svg"), glyph)
            app_count += 1
    # Standard symbolic app fallback, still original IRIQODE artwork.
    write_app_icon(apps / "application-default.svg", "document")
    index = ["[Icon Theme]","Name=IRIQODE","Comment=Original geometric IRIQODE desktop icons","Inherits=Adwaita,hicolor","Directories=apps/scalable,places/scalable,mimes/scalable",""]
    for directory in ("apps/scalable","places/scalable","mimes/scalable"):
        index.extend([f"[{directory}]","Size=48","Type=Scalable","MinSize=16","MaxSize=512","Context=" + directory.split("/")[0],""])
    (output_root / "index.theme").write_text("\n".join(index), encoding="utf-8")
    license_path = source_root / "vendor" / "iriqode-icons" / "LICENSE.txt"
    if license_path.is_file():
        shutil.copyfile(license_path, output_root / "THIRD-PARTY-LICENSE-IRIQODE-FILES.txt")
    (output_root / "README.txt").write_text(
        "IRIQODE desktop icon theme\n==========================\n\n"
        "Application icons are original IRIQODE geometric line-art SVGs. They do not use copied vendor icon artwork or macOS-style app tiles. "
        "Folder and file/MIME artwork is copied unchanged from the IRIQODE file-icon map. "
        "Unmapped desktop icons inherit from Adwaita and hicolor.\n",
        encoding="utf-8")
    if folder_count < 20 or mime_count < 100 or app_count < 50:
        fail(f"incomplete icon build: folders={folder_count}, MIME={mime_count}, apps={app_count}")
    print(f"Built original IRIQODE icon theme: {app_count} app aliases, {folder_count} folder aliases, {mime_count} MIME aliases.")

if __name__ == "__main__":
    main()
