# IRIQODE GTK

A cross-desktop GTK theme built from the IRIQODE 0.3.0 visual system.

> **Status:** Foundation in progress. GTK 3 and GTK 4 implementation is being established; desktop-shell and icon integrations are staged separately.

## Design constraints

- Preserve the IRIQODE syntax palette exactly; GTK is an application theme, not a code-editor syntax theme.
- Keep dark surfaces neutral-black: editor `#121111`, activity rail `#131211`, panels `#141414`, and raised/navigation surfaces `#181818`.
- Keep light surfaces soft and neutral rather than pure white.
- Use restrained spectral accents, clear focus states, and consistent geometry.
- Keep GTK 3, GTK 4, libadwaita, and desktop-shell styling as distinct compatibility layers.

## Development

Requires Node.js 20 or newer. No runtime dependencies.

```sh
npm run build
npm run validate
```

Generated GTK color definitions are written to `gtk-3.0/colors.css` and `gtk-4.0/colors.css` from the canonical JSON tokens in `tokens/`.

## Scope

The project targets GTK 3 and GTK 4 applications across GNOME, XFCE, MATE, Cinnamon, and other GTK-based desktops. GNOME Shell, window-manager decorations, icon themes, cursors, and libadwaita overrides are separate layers; GTK application styling does not theme those components automatically.

## License

MIT. See [LICENSE](LICENSE).
