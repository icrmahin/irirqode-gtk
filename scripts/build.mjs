import { mkdir, readFile, writeFile } from "node:fs/promises";
import { resolve } from "node:path";

for (const variant of ["dark", "light"]) {
  const tokens = JSON.parse(await readFile(resolve("tokens", variant + ".json"), "utf8"));
  for (const gtk of ["3", "4"]) {
    const dir = resolve("dist", "IRIQODE-" + variant, "gtk-" + gtk + ".0");
    await mkdir(dir, { recursive: true });
    const definitions = Object.entries(tokens.colors).map(([key, value]) =>
      gtk === "3" ? `@define-color ${key} ${value};` : `  --${key}: ${value};`
    ).join("\n");
    const palette = gtk === "3"
      ? `/* Generated from tokens/${variant}.json. */\n${definitions}\n`
      : `:root {\n${definitions}\n}\n`;
    await writeFile(resolve(dir, "colors.css"), palette);
    await writeFile(resolve(dir, "gtk.css"), await readFile(resolve("templates", "gtk" + gtk + ".css.tpl"), "utf8"));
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
