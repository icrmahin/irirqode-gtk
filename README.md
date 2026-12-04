# IRIQODE GTK

A cross-desktop GTK theme built from the IRIQODE 0.3.0 visual system.

> **Status:** GTK 3 / GTK 4 foundation implemented. Desktop-shell, libadwaita, icon, and cursor layers are not implemented yet.

## Design constraints

- Preserve the IRIQODE syntax palette exactly. GTK controls use a separate UI semantic palette.
- Dark surfaces stay neutral-black: canvas `#121111`, header `#131211`, panels `#141414`, raised surfaces `#181818`.
- Light surfaces use soft neutral grays, not a pure-white application canvas.
- Use restrained coral emphasis, visible focus states, and consistent geometry.
- GTK 3, GTK 4, libadwaita, and desktop-shell styling remain distinct compatibility layers.

## Build

Requires Node.js 20 or newer. No runtime dependencies.

```sh
npm run build
npm run validate
```

The build creates four installable theme variants under `dist/`:

- `dist/IRIQODE-dark/gtk-3.0`
- `dist/IRIQODE-dark/gtk-4.0`
- `dist/IRIQODE-light/gtk-3.0`
- `dist/IRIQODE-light/gtk-4.0`

Generated color definitions come from `tokens/dark.json` and `tokens/light.json`. Edit the tokens and templates, not generated output.

## Install for the current user

```sh
npm run build
bash scripts/install.sh dark
# or
bash scripts/install.sh light
```

The installer copies files into `${XDG_DATA_HOME:-~/.local/share}/themes`. Select the matching theme in your desktop's appearance settings. It does not modify system files.

## Compatibility boundaries

GTK application styling does not automatically theme GNOME Shell, XFWM4, Marco, Cinnamon Shell, or KDE Plasma. libadwaita applications follow their own supported styling model; third-party CSS overrides are not guaranteed. See [compatibility notes](docs/COMPATIBILITY.md).

## Project layout

- `tokens/`: canonical dark, light, and protected spectral palette.
- `templates/`: GTK-version-specific CSS.
- `scripts/`: build, validation, and per-user installation.
- `docs/`: color and compatibility specifications.

## License

MIT. See [LICENSE](LICENSE).
