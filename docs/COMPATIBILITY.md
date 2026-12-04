# Desktop compatibility

## GTK 3 and GTK 4

GTK 3 and GTK 4 have separate stylesheets. GTK 3 imports its generated semantic colors before widget rules. GTK 4 colors are inlined at build time for compatibility with older GTK 4 versions.

The installer puts the IRIQODE theme in both ~/.local/share/themes and ~/.themes, then updates GTK settings without deleting unrelated preferences. The application styles use a compact 10pt base and 4px/8px control padding.

## libadwaita

libadwaita applications do not reliably follow the selected system GTK theme. The installer therefore provides a separate stylesheet in ~/.config/gtk-4.0/gtk.css that imports the generated IRIQODE compatibility file. It overrides libadwaita's documented CSS custom properties (accent, window, view, headerbar, sidebar, card, dialog and popover roles) and common widget states with IRIQODE colors.

This is a GTK user-CSS override, not an official libadwaita theme API. Applications with custom CSS or hard-coded styles can still differ. Use --no-libadwaita-overrides to skip it. Flatpak apps receive user-level access to GTK 4 config, user themes and icons.

## GNOME Shell

WhiteSur GTK is the reference for component coverage and version-aware Shell selectors. IRIQODE does not import WhiteSur's palette or replace GNOME's native layout.

Each variant includes a dedicated gnome-shell/gnome-shell.css. The installer places it in ~/.themes/IRIQODE-Dark or ~/.themes/IRIQODE-Light, installs/enables the User Themes extension where available, and selects the corresponding Shell theme. On Wayland, log out and back in to reload the Shell stylesheet.

The Shell uses compact 10pt typography, 6px Quick Settings spacing, and a 38px minimum quick-toggle height. Both GNOME 44's .quick-menu-toggle/.quick-toggle-arrow and GNOME 48+'s .quick-toggle-has-menu/.quick-toggle-menu-button split-control classes are styled. Shell active states use dedicated monochrome tokens: light gray with dark foreground in dark mode, and dark gray with white foreground in light mode. GTK application controls retain the IRIQODE coral accent. The installer does not modify GNOME's global accent preference.

## Icon coverage

The IRIQODE icon theme is a complete desktop pack. It merges the pinned WhiteSur icon catalogue (applications, actions, devices, categories, emblems, places, MIME and status icons), then overlays IRIQODE's own folder and file/MIME artwork. The theme declares `Inherits=Adwaita,hicolor` as its final fallback. The pinned WhiteSur GPL-3.0 license and the original IRIQODE icon-artwork license are included in the installed icon directory.

## Cursor theme

The installer packages the prebuilt Xcursor and scalable cursor assets from the pinned WhiteSur Cursors source as `IRIQODE-Cursors`. It activates the theme through GNOME's cursor-theme setting, GTK 3/4 settings, KDE's `kcminputrc`, and Xfce/MATE/Cinnamon settings where their schemas are available. The GPL-3.0 license accompanies the installed cursor theme.

## KDE Plasma

The installer adds the IRIQODE color scheme under ~/.local/share/color-schemes and a Plasma Style under ~/.local/share/plasma/desktoptheme. The Plasma Style has Plasma 5 metadata and Plasma 6 metadata, a colors file, and Breeze fallback geometry. Plasma 6 also receives a Global Theme package under ~/.local/share/plasma/look-and-feel.

The installer applies the color scheme and Plasma Style directly. Plasma 6 additionally applies the IRIQODE Global Theme without the layout-reset option; the package contains no panel-layout template, so existing panels and widgets are retained. Qt controls continue to use the selected QStyle (normally Breeze), with IRIQODE colors supplied through the native Plasma color scheme; a custom Qt QStyle plugin is not included.

## Other desktops

- XFCE: GTK and icon themes are selected; XFWM4 decorations are not included.
- MATE: GTK and icon themes are selected; Marco decorations are not included.
- Cinnamon: GTK and icon themes are selected; Cinnamon Shell styling is not included.

## Distribution scope

The installer supports Debian/Ubuntu, Fedora/RHEL, Arch, openSUSE and Alpine package managers. Immutable/ostree systems require their host's package-layering process and are not modified.
