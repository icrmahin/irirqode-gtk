# IRIQODE Linux Themes

A Linux desktop theme built from the IRIQODE 0.3.0 visual system.

## Install

Run as your normal user, not with sudo:

    curl -fsSL https://raw.githubusercontent.com/icrmahin/irirqode-gtk/main/.install.sh | bash

For the light palette:

    curl -fsSL https://raw.githubusercontent.com/icrmahin/irirqode-gtk/main/.install.sh | bash -s -- light

The installer detects Debian/Ubuntu, Fedora/RHEL, Arch, openSUSE and Alpine. It installs build dependencies, builds both variants, prepares the actual IRIQODE VS Code file/folder artwork, then activates the detected desktop's appearance settings.

## Included components

- GTK 3 and GTK 4 application themes.
- GTK 4 user CSS overrides for common libadwaita colors and controls.
- GNOME Shell theme and User Themes extension activation, with compact Quick Settings and compatible split-toggle states.
- IRIQODE application, folder, file-type and MIME icons sourced from the IRIQODE VS Code mappings, with Adwaita fallback for standard system icons.
- KDE Plasma color schemes and Plasma Styles for Plasma 5/6, plus a Plasma 6 Global Theme package.
- Flatpak access to user GTK 4 config, theme and icon directories when Flatpak is installed.

## Compact layout

IRIQODE uses compact 10pt GTK/Shell typography, tighter control padding, a 6px Quick Settings grid, and 38px minimum quick-toggle height. It leaves GNOME's native grid and control layout intact.

The GNOME Shell split-toggle styling covers both the GNOME 44 arrow class and the newer GNOME 48+ menu-button class. The installer does not force a separate GNOME accent color.

## Icon coverage

IRIQODE supplies its own application mark, folders, and file/MIME icons. The icon theme inherits `Adwaita,hicolor` for everything it does not replace. This is intentional: the project does not attempt to recreate the complete GNOME system icon catalogue. The installer ensures the Adwaita icon theme is available.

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

Existing theme directories and modified GTK CSS files are backed up before replacement.

## Compatibility

- GNOME Shell themes require the User Themes extension. On Wayland, log out and back in after changing Shell themes.
- libadwaita has no supported global theme API. IRIQODE installs a user CSS override for common color roles and controls, but app-specific styles can still override it.
- KDE Plasma receives its native color scheme and Plasma Style. Plasma 6 also applies the IRIQODE Global Theme without resetting the panel layout. Qt controls keep the selected Qt widget style (normally Breeze); IRIQODE does not ship a QStyle plugin.
- Application-specific appearance settings can override desktop theme preferences.

WhiteSur is used as a reference for GTK/Shell component coverage and version-aware Quick Settings selectors; IRIQODE retains its own palette and implementation. See docs/COMPATIBILITY.md.

## Development

Requires Node.js 18+ and Python 3.9+.

    node scripts/build.mjs
    node scripts/validate.mjs
    python3 -m py_compile scripts/build-icon-theme.py
    bash -n .install.sh

Generated output is written to dist/. Edit tokens/ and templates/, not dist/.

The icon builder copies approved source artwork into IRIQODE-owned file/folder mappings and preserves the original MIT notice. It does not modify the pinned source.
