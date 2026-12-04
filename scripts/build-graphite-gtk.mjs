import { access, cp, mkdir, readFile, rm, writeFile } from "node:fs/promises";
import { resolve } from "node:path";
import { spawnSync } from "node:child_process";

const GRAPHITE_ROOT = resolve("vendor", "Graphite-gtk-theme");
const GRAPHITE_COMMIT = "364173f47407164948788e4abb5e2eb46600f71a";

function sassColorTokens(colors) {
  const map = [
    ["$primary", "accent"], ["$drop_target_color", "accent"], ["$indicator", "accent"],
    ["$titlebar-indicator", "accent"], ["$inverse-indicator", "accent"],
    ["$applet-primary", "accent"], ["$titlebar-primary", "accent"], ["$osd-primary", "accent"],
    ["$background", "window_bg"], ["$surface", "surface_bg"], ["$base", "view_bg"],
    ["$base-alt", "panel_bg"], ["$sidebg", "panel_bg"], ["$login-background", "panel_bg"],
    ["$tooltip", "surface_bg"], ["$system", "surface_bg"], ["$osd", "surface_bg"],
    ["$scrim", "panel_bg"], ["$scrim-alt", "surface_bg"], ["$titlebar", "header_bg"],
    ["$titlebar-backdrop", "header_bg"], ["$popover", "surface_bg"],
    ["$panel-solid", "panel_bg"], ["$panel", "panel_bg"], ["$button", "surface_bg"],
    ["$entry", "surface_bg"], ["$link", "link"], ["$link-visited", "link"],
    ["$warning", "warning"], ["$error", "danger"], ["$success", "success"],
    ["$suggested", "accent"], ["$destructive", "danger"], ["$frame", "border"],
    ["$side-frame", "border_subtle"], ["$border", "border"], ["$side-border", "border_subtle"],
    ["$solid-border", "border_strong"], ["$border-alt", "border"], ["$text", "text"],
    ["$text-secondary", "text_secondary"], ["$text-disabled", "text_disabled"],
    ["$text-secondary-disabled", "text_muted"], ["$track", "focus"],
    ["$track-disabled", "border_subtle"], ["$divider", "border"],
    ["$secondary-fill", "surface_alt"], ["$fill", "surface_alt"],
    ["$titlebar-text", "text"], ["$titlebar-text-secondary", "text_secondary"],
    ["$titlebar-text-disabled", "text_disabled"], ["$titlebar-text-secondary-disabled", "text_muted"],
    ["$titlebar-track", "focus"], ["$titlebar-track-disabled", "border_subtle"],
    ["$titlebar-divider", "border"], ["$titlebar-fill", "surface_alt"],
    ["$panel-text", "text"], ["$panel-text-secondary", "text_secondary"],
    ["$panel-text-disabled", "text_disabled"], ["$panel-text-secondary-disabled", "text_muted"],
    ["$panel-track", "focus"], ["$panel-track-disabled", "border_subtle"],
    ["$panel-divider", "border"], ["$panel-fill", "surface_alt"],
    ["$placeholder_text_color", "text_muted"]
  ];
  return [
    "/* IRIQODE semantic colors override Graphite's neutral defaults. */",
    ...map.map(([sassName, token]) => sassName + ": " + colors[token] + ";"),
    "$overlay-normal: rgba(" + colors.text + ", 0.04);",
    "$overlay-hover: rgba(" + colors.text + ", 0.08);",
    "$overlay-focus: rgba(" + colors.text + ", 0.10);",
    "$overlay-focus-hover: rgba(" + colors.text + ", 0.14);",
    "$overlay-active: rgba(" + colors.text + ", 0.16);",
    "$overlay-checked: rgba(" + colors.accent + ", 0.18);",
    "$overlay-selected: rgba(" + colors.accent + ", 0.12);"
  ].join("\n");
}

function compileSass(entryPath, outputPath) {
  const result = spawnSync("sassc", ["-t", "expanded", entryPath, outputPath], {
    cwd: GRAPHITE_ROOT,
    encoding: "utf8"
  });
  if (result.error) {
    throw new Error("Could not run sassc. Install SassC before building IRIQODE: " + result.error.message);
  }
  if (result.status !== 0) {
    throw new Error("Graphite GTK Sass compilation failed:\n" + (result.stderr || result.stdout || "sassc exited unsuccessfully"));
  }
}

async function compileVariant(gtkMajor, variant, colors, outputPath) {
  const gtkDir = resolve(GRAPHITE_ROOT, "src", "main", "gtk-" + gtkMajor + ".0");
  const entryPath = resolve(gtkDir, "gtk-IRIQODE-" + variant + ".scss");
  const drawingFile = gtkMajor === "3" ? "drawing-3.0" : "drawing-4.0";
  const commonFile = gtkMajor === "3" ? "common-3.0" : "common-4.0";
  const appsFile = gtkMajor === "3" ? "apps-3.0" : "apps-4.0";
  const topbar = variant === "dark" ? "dark" : "light";
  const source = [
    "/* Generated IRIQODE entrypoint; built on pinned Graphite GTK sources. */",
    "$variant: '" + variant + "';",
    "$topbar: '" + topbar + "';",
    "@import '../../sass/variables';",
    "@import '../../sass/colors';",
    sassColorTokens(colors),
    "@import '../../sass/gtk/" + drawingFile + "';",
    "@import '../../sass/gtk/" + commonFile + "';",
    "@import '../../sass/gtk/" + appsFile + "';",
    "@import '../../sass/gtk/colors-public';",
    ""
  ].join("\n");

  await writeFile(entryPath, source);
  try {
    compileSass(entryPath, outputPath);
    const css = await readFile(outputPath, "utf8");
    if (css.length < 20000) {
      throw new Error("Graphite GTK " + gtkMajor + " stylesheet is unexpectedly small (" + css.length + " bytes).");
    }
    return css;
  } finally {
    await rm(entryPath, { force: true });
  }
}

export async function buildGraphiteGtk(variant, tokens, dirRoot) {
  const revision = spawnSync("git", ["rev-parse", "HEAD"], { cwd: GRAPHITE_ROOT, encoding: "utf8" });
  if (revision.status !== 0 || revision.stdout.trim() !== GRAPHITE_COMMIT) {
    throw new Error("Graphite GTK source must be checked out at pinned commit " + GRAPHITE_COMMIT + ".");
  }
  const sassDir = resolve(GRAPHITE_ROOT, "src", "sass");
  const tweakSource = resolve(sassDir, "_tweaks.scss");
  const tweakTemp = resolve(sassDir, "_tweaks-temp.scss");
  const tweakBackup = await readFile(tweakTemp, "utf8").catch(() => null);
  const tweaks = (await readFile(tweakSource, "utf8"))
    .replace("$compact: 'false';", "$compact: 'true';")
    .replace("$sidebar: 'styled';", "$sidebar: 'normal';");

  if (!tweaks.includes("$compact: 'true';") || !tweaks.includes("$sidebar: 'normal';")) {
    throw new Error("Pinned Graphite tweak defaults changed; review compact/sidebar overrides before building.");
  }

  const buildRoot = resolve("dist", ".graphite-build");
  await mkdir(buildRoot, { recursive: true });
  const gtk3Dir = resolve(dirRoot, "gtk-3.0");
  const gtk4Dir = resolve(dirRoot, "gtk-4.0");
  await mkdir(gtk3Dir, { recursive: true });
  await mkdir(gtk4Dir, { recursive: true });
  const assets = resolve(GRAPHITE_ROOT, "src", "assets", "gtk", "assets");
  await access(resolve(assets, "scale-horz-marks-after-slider.png"));
  await access(resolve(GRAPHITE_ROOT, "LICENSE"));

  try {
    await writeFile(tweakTemp, tweaks);
    const gtk3BasePath = resolve(buildRoot, "IRIQODE-" + variant + "-gtk3.css");
    const gtk4BasePath = resolve(buildRoot, "IRIQODE-" + variant + "-gtk4.css");
    const [gtk3Base, gtk4Base] = await Promise.all([
      compileVariant("3", variant, tokens.colors, gtk3BasePath),
      compileVariant("4", variant, tokens.colors, gtk4BasePath)
    ]);

    const gtk3Template = await readFile(resolve("templates", "gtk3.css.tpl"), "utf8");
    const gtk4Template = await readFile(resolve("templates", "gtk4.css.tpl"), "utf8");
    const gtk3Overrides = gtk3Template.replace(/^@import url\("colors\.css"\);\s*/, "");
    const gtk4Overrides = gtk4Template.replace(/var\(--([a-zA-Z0-9_-]+)\)/g, (match, key) => {
      if (!tokens.colors[key]) throw new Error("Missing GTK 4 color token: " + key);
      return tokens.colors[key];
    });
    if (gtk3Overrides === gtk3Template) {
      throw new Error("GTK 3 override template must not import colors.css after Graphite rules.");
    }
    if (gtk4Overrides.includes("var(--")) throw new Error("Unresolved GTK 4 CSS token.");

    const definitions = Object.entries(tokens.colors)
      .map(([key, value]) => "@define-color " + key + " " + value + ";")
      .join("\n");
    await writeFile(resolve(gtk3Dir, "colors.css"),
      "/* IRIQODE semantic tokens. Generated from tokens/" + variant + ".json. */\n" + definitions + "\n");
    await writeFile(resolve(gtk3Dir, "gtk.css"),
      '@import url("colors.css");\n\n' + gtk3Base + "\n\n/* IRIQODE compact semantic component layer. */\n" + gtk3Overrides);
    await writeFile(resolve(gtk4Dir, "colors.css"),
      "/* GTK 4 colors are inlined in gtk.css from tokens/" + variant + ".json. */\n");
    await writeFile(resolve(gtk4Dir, "gtk.css"),
      gtk4Base + "\n\n/* IRIQODE compact semantic component layer. */\n" + gtk4Overrides);

    await cp(assets, resolve(gtk3Dir, "assets"), { recursive: true });
    await cp(assets, resolve(gtk4Dir, "assets"), { recursive: true });
    await cp(resolve(GRAPHITE_ROOT, "LICENSE"), resolve(dirRoot, "Graphite-LICENSE.txt"));
  } finally {
    if (tweakBackup === null) await rm(tweakTemp, { force: true });
    else await writeFile(tweakTemp, tweakBackup);
  }
}
