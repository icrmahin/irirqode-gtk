# Compatibility boundaries

- GTK 3 uses GTK's `@define-color` mechanism and targets GTK 3.24.
- GTK 4 colors are inlined by the build script, so generated stylesheets do not require CSS custom-property support and can load on older GTK 4 versions.
- GTK 3 and GTK 4 stylesheets are maintained separately.
- libadwaita applications follow their supported styling model. Third-party GTK CSS overrides are not an officially supported universal theming API; this project does not patch system libraries or application resources.
- GNOME Shell is separate from GTK application styling.
- XFCE GTK styling and XFWM4 decorations are separate.
- MATE GTK styling and Marco decorations are separate.
- Cinnamon GTK styling and Cinnamon Shell are separate.
- KDE Plasma's Qt shell and Qt apps require a separate Qt theme; this project styles GTK applications and installs a separate freedesktop icon theme.
- The installer writes only to the current user's data and config directories. It does not overwrite system-owned files.
- The installer supports Debian/Ubuntu, Fedora/RHEL, Arch, openSUSE and Alpine package-manager families. Atomic/immutable variants may require their host-specific package layering workflow.
