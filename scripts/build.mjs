import { mkdir, readFile, writeFile } from "node:fs/promises";
import { resolve } from "node:path";

const spectral = JSON.parse(await readFile(resolve("tokens", "spectral.json"), "utf8")).colors;

function shellColor(value) {
  const hex = value.trim();
  const match = /^#([0-9a-f]{6})([0-9a-f]{2})?$/i.exec(hex);
  if (!match) return value;
  const rgb = match[1].match(/../g).map(channel => parseInt(channel, 16));
  if (!match[2]) return hex.toUpperCase();
  const alpha = (parseInt(match[2], 16) / 255).toFixed(3).replace(/0+$/, "").replace(/\.$/, "");
  return `rgba(${rgb[0]}, ${rgb[1]}, ${rgb[2]}, ${alpha})`;
}

for (const variant of ["dark", "light"]) {
  const tokens = JSON.parse(await readFile(resolve("tokens", variant + ".json"), "utf8"));
  const dirRoot = resolve("dist", "IRIQODE-" + variant);
  for (const gtk of ["3", "4"]) {
    const dir = resolve(dirRoot, "gtk-" + gtk + ".0");
    await mkdir(dir, { recursive: true });
    const template = await readFile(resolve("templates", "gtk" + gtk + ".css.tpl"), "utf8");
    if (gtk === "3") {
      const definitions = Object.entries(tokens.colors).map(([key, value]) => `@define-color ${key} ${value};`).join("\n");
      await writeFile(resolve(dir, "colors.css"), `/* Generated from tokens/${variant}.json. Do not edit. */\n${definitions}\n`);
      await writeFile(resolve(dir, "gtk.css"), template);
    } else {
      // Inline tokens at build time for compatibility with GTK 4.0–4.15.
      const stylesheet = template.replace(/var\(--([a-zA-Z0-9_-]+)\)/g, (match, key) => {
        if (!tokens.colors[key]) throw new Error(`Missing GTK 4 color token: ${key}`);
        return tokens.colors[key];
      });
      if (/var\(--/.test(stylesheet)) throw new Error("Unresolved GTK 4 CSS custom property.");
      await writeFile(resolve(dir, "colors.css"), `/* GTK 4 colors are inlined in gtk.css from tokens/${variant}.json. */\n`);
      await writeFile(resolve(dir, "gtk.css"), stylesheet);
    }
  }

  const shellDir = resolve(dirRoot, "gnome-shell");
  await mkdir(shellDir, { recursive: true });
  const shellTemplate = await readFile(resolve("templates", "gnome-shell.css.tpl"), "utf8");
  const shellTokens = {
    ...tokens.colors,
    shell_border: variant === "dark" ? "rgba(255, 255, 255, 0.15)" : "rgba(41, 41, 37, 0.18)",
    shell_border_subtle: variant === "dark" ? "rgba(255, 255, 255, 0.09)" : "rgba(41, 41, 37, 0.10)",
    shell_border_strong: variant === "dark" ? "rgba(255, 255, 255, 0.28)" : "rgba(41, 41, 37, 0.28)",
    scrollbar: variant === "dark" ? "rgba(252, 252, 252, 0.20)" : "rgba(41, 41, 37, 0.22)",
    accent: shellColor(tokens.colors.accent),
    accent_hover: shellColor(tokens.colors.accent_hover),
    accent_text: shellColor(tokens.colors.accent_text),
    danger: shellColor(tokens.colors.danger),
    focus: shellColor(tokens.colors.focus),
    text: shellColor(tokens.colors.text),
    text_secondary: shellColor(tokens.colors.text_secondary),
    text_muted: shellColor(tokens.colors.text_muted),
    text_disabled: shellColor(tokens.colors.text_disabled),
    window_bg: shellColor(tokens.colors.window_bg),
    surface_bg: shellColor(tokens.colors.surface_bg),
    surface_alt: shellColor(tokens.colors.surface_alt),
    surface_hover: shellColor(tokens.colors.surface_hover),
    surface_active: shellColor(tokens.colors.surface_active),
    panel_bg: shellColor(tokens.colors.panel_bg),
    header_bg: shellColor(tokens.colors.header_bg),
    border: variant === "dark" ? "rgba(255, 255, 255, 0.15)" : "rgba(41, 41, 37, 0.18)",
    scrollbar_hover: variant === "dark" ? "rgba(252, 252, 252, 0.34)" : "rgba(41, 41, 37, 0.34)",
    spectral_coral: spectral.coral,
    spectral_violet: spectral.violet,
  };
  const shellStylesheet = shellTemplate.replace(/var\(--([a-zA-Z0-9_-]+)\)/g, (match, key) => {
    if (!shellTokens[key]) throw new Error(`Missing GNOME Shell token: ${key}`);
    return shellTokens[key];
  });
  if (/var\(--/.test(shellStylesheet)) throw new Error("Unresolved GNOME Shell CSS token.");
  await writeFile(resolve(shellDir, "gnome-shell.css"), shellStylesheet);

  await writeFile(resolve(dirRoot, "index.theme"), `[Desktop Entry]
Type=X-GNOME-Metatheme
Name=IRIQODE-${variant}
Comment=IRIQODE neutral spectral GTK and GNOME Shell theme
Encoding=UTF-8

[X-GNOME-Metatheme]
GtkTheme=IRIQODE-${variant}
IconTheme=IRIQODE
ShellTheme=IRIQODE-${variant}
`);
}
console.log("Built GTK 3, GTK 4 and GNOME Shell dark/light variants in dist/.");
