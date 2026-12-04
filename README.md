# IRIQODE GTK

A GTK 3/4 and GNOME Shell theme built from the IRIQODE 0.3.0 visual system, with the original IRIQODE folder artwork and app icon adapted into a Linux icon theme.

## One-command install

Run from a terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/icrmahin/irirqode-gtk/main/.install.sh | bash
```

The installer detects Debian/Ubuntu, Fedora/RHEL, Arch, openSUSE, and Alpine families; installs required system packages; installs Node.js 26 LTS from NodeSource on Debian/Ubuntu and RPM-based systems where supported; clones the IRIQODE VS Code source and its pinned Nacre icon submodule; generates the GTK stylesheets and icon theme; then configures the current user's desktop settings.

Choose the light theme:

```sh
curl -fsSL https://raw.githubusercontent.com/icrmahin/irirqode-gtk/main/.install.sh | bash -s -- light
```

Or run from a local checkout:

```sh
bash .install.sh dark
bash .install.sh light
```

The script uses administrator privileges only for package installation. Theme files are installed under `$XDG_DATA_HOME/themes` and `$XDG_DATA_HOME/icons`; it does not overwrite system theme files.

## What is installed

- **GTK 3 and GTK 4:** matching dark or light application stylesheets.
- **GNOME Shell:** a dedicated dark/light Shell stylesheet for the top panel, overview, dash, menus, quick settings, notifications and dialogs. The installer installs and enables the User Themes extension when GNOME is detected.
- **IRIQODE icon theme:** original IRIQODE app icon, purpose-colored folder artwork and open states, the full folder-name mapping, and MIME aliases generated from the full file-extension map sourced from the IRIQODE VS Code repository.
- **Distro dependencies:** Git, Node.js, Python 3, GTK runtimes, GLib/GSettings schemas, SVG support, and the hicolor/Adwaita base icon themes.
- **Desktop activation:** GNOME, Cinnamon, MATE, XFCE, KDE Plasma, or GTK settings files when no desktop-specific backend is available.

## Design constraints

- Preserve the IRIQODE syntax palette exactly; GTK widgets use a separate semantic UI palette.
- Dark surfaces stay neutral-black: canvas `#121111`, header `#131211`, panels `#141414`, raised surfaces `#181818`.
- Light surfaces use soft neutral grays rather than a pure-white canvas.
- GTK 3 and GTK 4 are implemented separately. GTK 4 colors are inlined at build time to support older GTK 4 releases as well.
- libadwaita and desktop-shell theming remain separate compatibility layers.

## Development

Requires Node.js 16.7 or newer:

```sh
node scripts/build.mjs
node scripts/validate.mjs
```

Generated builds are written to `dist/`. Edit `tokens/` and `templates/`, not generated output.

## Icon artwork and license

The installer clones the IRIQODE VS Code repository with its pinned Nacre submodule and runs IRIQODE's existing icon preparation script. This preserves the same source SVGs, multicolor folder inset artwork, semantic folder colors, and IRIQODE app icon. The Nacre MIT license is included with the installed icon theme.

## Compatibility limits

GNOME Shell has its own stylesheet and requires the User Themes extension; the installer now installs/enables it when GNOME is detected. GTK styling does not automatically theme XFWM4, Marco, Cinnamon Shell, or KDE Plasma's Qt applications. libadwaita applications use their own styling model and are not force-patched. On GNOME Wayland, log out and back in after installation to reload the Shell theme. See [compatibility notes](docs/COMPATIBILITY.md).

## License

See [LICENSE](LICENSE) for this repository's code and the [Nacre MIT license](https://github.com/icrmahin/Nacre/blob/main/LICENSE.txt) for Nacre icon artwork.
