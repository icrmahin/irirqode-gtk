# IRIQODE Linux Themes

A compact Linux desktop theme built around the IRIQODE visual system.

## Install

Run as your normal user, not with sudo:

    curl -fsSL https://raw.githubusercontent.com/icrmahin/irirqode-gtk/main/.install.sh | bash

For the light palette:

    curl -fsSL https://raw.githubusercontent.com/icrmahin/irirqode-gtk/main/.install.sh | bash -s -- light

The installer detects Debian/Ubuntu, Fedora/RHEL, Arch, openSUSE and Alpine. It installs build dependencies, compiles both variants from the pinned Graphite GTK Sass foundation with IRIQODE semantic colors and compact sizing, generates the original IRIQODE application icon set, preserves the existing IRIQODE folder/file artwork, then activates the detected desktop's appearance settings.

## Included components

- Complete Graphite-based GTK 3 and GTK 4 widget stylesheets, compiled from the pinned Graphite source and layered with IRIQODE semantic colors, compact sizing and component overrides.
- Graphite GTK control assets and its upstream license are bundled with the generated theme.
- GTK 4 user CSS overrides for common libadwaita colors and controls.
- GNOME Shell theme with a consistent spacing, sizing and alignment system for the top panel, Quick Settings, menus, notifications, overview and OSD.
- Original IRIQODE application icons: geometric line-art SVGs, no copied macOS/WhiteSur application artwork and no rounded-square app tiles.
- Existing IRIQODE folder and file/MIME icons, copied unchanged from the IRIQODE file-icon map.
- KDE Plasma color schemes and Plasma Styles for Plasma 5/6, plus a Plasma 6 Global Theme package.
- Xcursor theme support for GNOME, KDE Plasma, XFCE, Cinnamon and MATE.
- Flatpak access to user GTK 4 config, theme and icon directories when Flatpak is installed.

## Desktop icon design

Application icons use a consistent 48px vector grid, neutral strokes and a restrained coral marker. Their silhouettes are original IRIQODE geometry rather than vendor logos or macOS-style icon tiles. Common desktop applications receive dedicated aliases; unknown applications fall back to Adwaita/hicolor.

Folder and file/MIME SVGs are sourced from the existing IRIQODE VS Code file-icon map and are copied without recoloring or redesign. The VS Code product icons and syntax palette are not modified by this repository.

## GNOME Shell alignment

Shell components use a shared 4px spacing rhythm, consistent 6–8px radii, compact 10pt typography, 32px panel height, equal-height Quick Settings controls and aligned menu/notification rows. The Shell active accent remains monochrome; GTK application controls retain the IRIQODE coral accent.

## Color system

The desktop UI palette is separate from the VS Code syntax palette. The original spectral syntax tokens in tokens/spectral.json are protected and checked by validation.

Dark surface hierarchy:
- Canvas #121111
- Header #131211
- Panels #141414
- Raised surface #181818

Light surfaces use neutral off-whites with readable dark text. Contrast validation checks primary, secondary, muted and disabled text against the core surfaces.

## Switch variant

From a local checkout:

    bash .install.sh dark
    bash .install.sh light

Use --no-activate to install without changing desktop settings, or --no-libadwaita-overrides to skip the GTK 4 user CSS integration.

Existing theme directories, icon themes, cursor themes and modified GTK CSS files are backed up before replacement.

## Compatibility

- GNOME Shell themes require the User Themes extension. On Wayland, log out and back in after changing Shell themes.
- libadwaita has no supported global theme API. IRIQODE installs a user CSS override for common color roles and controls, but app-specific styles can still override it.
- KDE Plasma receives its native color scheme and Plasma Style. Plasma 6 also applies the IRIQODE Global Theme without resetting the panel layout. Qt controls keep the selected Qt widget style (normally Breeze); IRIQODE does not ship a QStyle plugin.
- Application-specific appearance settings can override desktop theme preferences.

See docs/COMPATIBILITY.md.

## Development

Requires Node.js 18+, Python 3.9+ and SassC (`sassc`). The Graphite GTK source is pinned as a Git submodule and compiled during the build.

    node scripts/build.mjs
    node scripts/validate.mjs
    python3 -m py_compile scripts/build-icon-theme.py
    bash -n .install.sh

Generated output is written to dist/. Edit tokens/ and templates/, not dist/.
