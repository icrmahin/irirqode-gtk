# Desktop compatibility

## GTK 3 and GTK 4

GTK 3 and GTK 4 are compiled from the repository-pinned Graphite GTK Sass source. Graphite supplies the complete widget-state, control, list, input, menu and application-selector coverage; IRIQODE then overrides its semantic color roles and compact component dimensions. The generated package includes Graphite control assets and the upstream license. GTK 3 imports IRIQODE semantic colors before its rules. GTK 4 colors are inlined at build time for compatibility with older GTK 4 versions. The builder requires SassC and an initialized Graphite submodule.

## libadwaita

libadwaita applications do not reliably follow the selected system GTK theme. IRIQODE installs a user CSS override for common color roles and controls. This is not an official libadwaita theme API; application-specific styles can still override it.

## GNOME Shell

The Shell stylesheet is an independent St CSS theme. It uses a measured 4px spacing rhythm, shared control heights, aligned popup rows, consistent radii and a compact 32px top panel. Quick Settings tiles share equal minimum dimensions and consistent gaps; split controls align with the main tile. Calendar cells, notification actions, search results, dash and OSD controls use the same spacing and surface hierarchy.

Shell active states use dedicated monochrome tokens: light gray with dark foreground in dark mode, and dark gray with white foreground in light mode. GTK application controls retain the IRIQODE coral accent. GNOME's native layout remains responsible for actor placement and responsive behavior.

GNOME Shell themes require the User Themes extension. On Wayland, log out and back in after changing the Shell stylesheet.

## Icon coverage

Application icons are generated as original IRIQODE geometric line-art SVGs on a shared 48px grid. They are not copied from WhiteSur, macOS or another third-party desktop icon pack. Common application desktop IDs have dedicated aliases; unknown applications inherit from Adwaita and hicolor.

The existing IRIQODE folder and file/MIME SVG artwork is copied unchanged from the IRIQODE VS Code file-icon map. This build does not modify the VS Code extension, its product icons or its syntax palette.

## Cursor theme

The installer packages a pinned Xcursor source as IRIQODE-Cursors and activates it through GNOME, GTK, KDE, XFCE, MATE and Cinnamon settings where available. The cursor assets remain a separate component from the application icon pack.

## KDE Plasma

The installer adds the IRIQODE color scheme and Plasma Style. Plasma 6 also receives a Global Theme package without resetting the panel layout. Qt controls continue to use the selected QStyle (normally Breeze); IRIQODE does not ship a QStyle plugin.

## Other desktops

- XFCE: GTK and icon themes are selected; XFWM4 decorations are not included.
- MATE: GTK and icon themes are selected; Marco decorations are not included.
- Cinnamon: GTK and icon themes are selected; Cinnamon Shell styling is not included.

## Distribution scope

The installer supports Debian/Ubuntu, Fedora/RHEL, Arch, openSUSE and Alpine package managers. Immutable/ostree systems require their host's package-layering process and are not modified.
