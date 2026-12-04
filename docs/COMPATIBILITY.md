# Compatibility boundaries

- GTK 3 targets GTK 3.24; GTK 4 has an independent stylesheet.
- libadwaita apps follow their supported styling model. Third-party GTK CSS overrides are not an officially supported universal theming API; no system libraries or application resources are patched here.
- GNOME Shell is separate from GTK application styling.
- XFCE GTK styling and XFWM4 decorations are separate.
- MATE GTK styling and Marco decorations are separate.
- Cinnamon GTK styling and Cinnamon Shell are separate.
- KDE Plasma's Qt shell and Qt apps require a separate Qt theme; this project only styles GTK apps.
- User installation should target `~/.themes` or the user's theme directory. Never overwrite system-owned files.
