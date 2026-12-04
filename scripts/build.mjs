import { mkdir, readFile, writeFile } from "node:fs/promises";
import { resolve } from "node:path";

for (const variant of ["dark", "light"]) {
  const tokens = JSON.parse(await readFile(resolve("tokens", variant + ".json"), "utf8"));
  for (const gtk of ["3", "4"]) {
    const dir = resolve("dist", "IRIQODE-" + variant, "gtk-" + gtk + ".0");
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
  await writeFile(resolve("dist", "IRIQODE-" + variant, "index.theme"), `[Desktop Entry]
Type=X-GNOME-Metatheme
Name=IRIQODE-${variant}
Comment=IRIQODE neutral spectral GTK theme
Encoding=UTF-8
`);
}
console.log("Built GTK 3 and GTK 4 dark/light variants in dist/.");
