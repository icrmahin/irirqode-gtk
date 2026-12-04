import { mkdir, readFile, writeFile } from "node:fs/promises";
import { resolve } from "node:path";
for (const variant of ["dark", "light"]) {
  const tokens = JSON.parse(await readFile(resolve("tokens", variant + ".json"), "utf8"));
  const colors = Object.entries(tokens.colors).map(([k,v]) => `@define-color ${k} ${v};`).join("\n");
  for (const gtk of ["3", "4"]) {
    const dir = resolve("dist", "IRIQODE-" + variant, "gtk-" + gtk + ".0");
    await mkdir(dir, { recursive: true });
    await writeFile(resolve(dir, "colors.css"), `/* Generated from tokens/${variant}.json. Do not edit. */\n${colors}\n`);
    await writeFile(resolve(dir, "gtk.css"), await readFile(resolve("templates", "gtk" + gtk + ".css.tpl"), "utf8"));
  }
}
console.log("Built GTK 3 and GTK 4 dark/light variants in dist/.");
