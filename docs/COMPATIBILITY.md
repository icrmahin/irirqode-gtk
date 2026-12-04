# Desktop compatibility

## GTK 3 and GTK 4

GTK 3 and GTK 4 have separate stylesheets. GTK 3 imports its generated semantic colors before widget rules. GTK 4 colors are inlined at build time for compatibility with older GTK 4 versions.

The installer puts the IRIQODE theme in both ~/.local/share/themes and ~/.themes, then updates GTK settings without deleting unrelated preferences.

## libadwaita

libadwaita applications do not reliably follow the selected system GTK theme. The installer therefore provides a separate stylesheet in ~/.config/gtk-4.0/gtk.css that imports the generated IRIQODE compatibility file. It overrides libadwaita's documented CSS custom properties (accent, window, view, headerbar, sidebar, card, dialog and popover roles) and common widget states with IRIQODE colors.

This is a GTK user-CSS override, not an official libadwaita theme API. Applications with custom CSS or hard-coded styles can still differ. Use --no-libadwaita-overrides to skip it. Flatpak apps receive user-level access to GTK 4 config, user themes and icons.

## GNOME Shell

Each variant includes a dedicated gnome-shell/gnome-shell.css. The installer places it in ~/.themes/IRIQODE-Dark or ~/.themes/IRIQODE-Light, installs/enables the User Themes extension where available, and selects the corresponding Shell theme. On Wayland, log out and back in to reload the Shell stylesheet.

## KDE Plasma

The installer adds the IRIQODE color scheme under ~/.local/share/color-schemes and a Plasma Style under ~/.local/share/plasma/desktoptheme. The Plasma Style has Plasma 5 metadata and Plasma 6 metadata, a colors file, and Breeze fallback geometry. Plasma 6 also receives a Global Theme package under ~/.local/share/plasma/look-and-feel.

The installer applies the color scheme and Plasma Style directly. Plasma 6 additionally applies the IRIQODE Global Theme without the layout-reset option; the package contains no panel-layout template, so existing panels and widgets are retained. Qt controls continue to use the selected QStyle (normally Breeze), with IRIQODE colors supplied through the native Plasma color scheme; a custom Qt QStyle plugin is not included.

## Other desktops

- XFCE: GTK and icon themes are selected; XFWM4 decorations are not included.
- MATE: GTK and icon themes are selected; Marco decorations are not included.
- Cinnamon: GTK and icon themes are selected; Cinnamon Shell styling is not included.

## Distribution scope

The installer supports Debian/Ubuntu, Fedora/RHEL, Arch, openSUSE and Alpine package managers. Immutable/ostree systems require their host's package-layering process and are not modified.
