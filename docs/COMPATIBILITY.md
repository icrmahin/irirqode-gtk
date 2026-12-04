# Compatibility boundaries

- GTK 3 uses GTK's `@define-color` mechanism and targets GTK 3.24.
- GTK 4 colors are inlined by the build script, so generated stylesheets do not require CSS custom-property support and can load on older GTK 4 versions.
- GTK 3 and GTK 4 stylesheets are maintained separately.
- GNOME Shell has a separate `gnome-shell/gnome-shell.css` theme in each variant. The installer installs the official User Themes extension, enables it, and selects the matching `IRIQODE-dark` or `IRIQODE-light` theme when GNOME is detected. The extension is required because GNOME Shell does not load user shell themes without it. On Wayland, log out and back in to reload Shell CSS.
- GTK and GNOME Shell themes affect the Shell and ordinary GTK applications. libadwaita applications follow their own styling model; third-party GTK CSS overrides are not an officially supported universal theming API, and this project does not patch system libraries or application resources.
- XFCE GTK styling and XFWM4 decorations are separate.
- MATE GTK styling and Marco decorations are separate.
- Cinnamon GTK styling and Cinnamon Shell are separate.
- KDE Plasma's Qt shell and Qt apps require a separate Qt theme; this project styles GTK applications and installs a separate freedesktop icon theme.
- The installer writes theme files only to the current user's data directory and does not overwrite system-owned theme files.
- The installer supports Debian/Ubuntu, Fedora/RHEL, Arch, openSUSE and Alpine package-manager families. Atomic/immutable variants require the host's package-layering workflow.
