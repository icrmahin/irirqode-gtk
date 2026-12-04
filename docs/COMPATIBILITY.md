# Compatibility boundaries

- GTK 3 targets GTK 3.24 and uses GTK's `@define-color` mechanism.
- GTK 4 targets GTK 4.16 or newer and uses standard CSS custom properties (`:root` and `var()`). GTK 4.16 introduced support for CSS custom properties; older GTK 4 builds are outside this stylesheet's support range.
- GTK 3 and GTK 4 have independent stylesheets and must be tested independently.
- libadwaita apps follow their supported styling model. Third-party GTK CSS overrides are not an officially supported universal theming API; no system libraries or application resources are patched here.
- GNOME Shell is separate from GTK application styling.
- XFCE GTK styling and XFWM4 decorations are separate.
- MATE GTK styling and Marco decorations are separate.
- Cinnamon GTK styling and Cinnamon Shell are separate.
- KDE Plasma's Qt shell and Qt apps require a separate Qt theme; this project only styles GTK apps.
- User installation targets the user's theme directory. Never overwrite system-owned files.
