# IRIQODE GTK color system

The GTK foundation uses IRIQODE 0.3.0 workbench values from `icrmahin/IRIQODE`:
- Dark and light surfaces: `themes/iriqode-color-theme.json` and `themes/iriqode-light-color-theme.json`.
- Syntax colors: `tokenColors` and `semanticTokenColors` in those themes.

The GTK-specific canonical tokens are in `tokens/dark.json` and `tokens/light.json`. The spectral reference is in `tokens/spectral.json` and is preserved verbatim. It must not be reassigned or altered during GTK widget styling.

| Role | Dark | Light |
| --- | --- | --- |
| Canvas | `#121111` | `#E9E8E2` |
| Header | `#131211` | `#DAD9D3` |
| Panels | `#141414` | `#E2E1DB` |
| Raised controls | `#181818` | `#F0EFEA` |
| Text | `#FCFCFC` | `#292925` |
| Selection | `#302F2C` | `#D2D7DD` |

Light mode uses a darker coral UI accent for legibility. This does not change the editor's spectral syntax colors.


## GNOME Shell accent

GNOME Shell uses a separate monochrome active-state palette. Dark mode uses a light gray active surface with a near-black foreground; light mode uses a charcoal active surface with a white foreground. GTK application controls retain the IRIQODE coral accent. The Shell tokens do not mutate the protected VS Code spectral syntax palette.
