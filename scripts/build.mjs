import { mkdir, readFile, writeFile } from "node:fs/promises";
import { resolve } from "node:path";

const spectral = JSON.parse(await readFile(resolve("tokens", "spectral.json"), "utf8")).colors;

function shellColor(value) {
  const match = /^#([0-9a-f]{6})([0-9a-f]{2})?$/i.exec(value.trim());
  if (!match) return value;
  const [r,g,b] = match[1].match(/../g).map(part => parseInt(part, 16));
  if (!match[2]) return `rgb(${r}, ${g}, ${b})`;
  const a = (parseInt(match[2], 16) / 255).toFixed(3).replace(/0+$/, "").replace(/\.$/, "");
  return `rgba(${r}, ${g}, ${b}, ${a})`;
}

function toKdeRgb(hex) {
  return hex.slice(1).match(/../g).map(part => String(parseInt(part, 16))).join(",");
}

function kdeScheme(variant, c) {
  const role = {
    bg: c.window_bg,
    view: c.view_bg,
    header: c.header_bg,
    panel: c.panel_bg,
    raised: c.surface_bg,
    alternate: c.surface_alt,
    hover: c.surface_hover,
    text: c.text,
    secondary: c.text_secondary,
    muted: c.text_muted,
    accent: c.accent,
    accentText: c.accent_text,
    link: c.link,
    danger: c.danger,
    warning: c.warning,
    success: c.success,
    focus: c.focus
  };
  const rgb = key => toKdeRgb(role[key]);
  const generalName = variant === "dark" ? "IRIQODE Dark" : "IRIQODE Light";
  const windowBg = rgb("bg");
  const viewBg = rgb("view");
  const headerBg = rgb("header");
  const raisedBg = rgb("raised");
  const buttonBg = variant === "dark" ? rgb("panel") : rgb("raised");
  const foreground = rgb("text");
  const secondary = rgb("secondary");
  const muted = rgb("muted");
  const accent = rgb("accent");
  const accentText = rgb("accentText");
  const link = rgb("link");
  const danger = rgb("danger");
  const warning = rgb("warning");
  const success = rgb("success");
  const focus = rgb("focus");
  const fill = (background, alternate, foregroundNormal, foregroundInactive) => [
    `BackgroundAlternate=${alternate}`,
    `BackgroundNormal=${background}`,
    `DecorationFocus=${focus}`,
    `DecorationHover=${accent}`,
    `ForegroundActive=${accent}`,
    `ForegroundInactive=${foregroundInactive}`,
    `ForegroundLink=${link}`,
    `ForegroundNegative=${danger}`,
    `ForegroundNeutral=${warning}`,
    `ForegroundNormal=${foregroundNormal}`,
    `ForegroundPositive=${success}`,
    `ForegroundVisited=${link}`
  ].join("\n");
  const sections = [
    `[Colors:Button]\n${fill(buttonBg, rgb("alternate"), foreground, secondary)}`,
    `[Colors:Complementary]\n${fill(windowBg, rgb("panel"), foreground, secondary)}`,
    `[Colors:Header]\n${fill(headerBg, rgb("panel"), foreground, secondary)}`,
    `[Colors:Header][Inactive]\n${fill(rgb("panel"), headerBg, secondary, muted)}`,
    `[Colors:Selection]\n${fill(accent, rgb("alternate"), accentText, secondary)}`,
    `[Colors:Tooltip]\n${fill(raisedBg, rgb("alternate"), foreground, secondary)}`,
    `[Colors:View]\n${fill(viewBg, rgb("alternate"), foreground, muted)}`,
    `[Colors:Window]\n${fill(windowBg, rgb("panel"), foreground, secondary)}`,
    `[General]\nColorScheme=IRIQODE-${variant === "dark" ? "Dark" : "Light"}\nName=${generalName}\nshadeSortColumn=true`,
    `[KDE]\ncontrast=4`,
    `[WM]\nactiveBackground=${headerBg}\nactiveBlend=${foreground}\nactiveForeground=${foreground}\ninactiveBackground=${rgb("panel")}\ninactiveBlend=${secondary}\ninactiveForeground=${secondary}`
  ];
  return [
    "# IRIQODE Plasma color scheme",
    "# Generated from the IRIQODE semantic color tokens.",
    "[ColorEffects:Disabled]",
    `Color=${muted}`,
    "ColorAmount=0",
    "ColorEffect=0",
    "ContrastAmount=0.65",
    "ContrastEffect=1",
    "IntensityAmount=0.1",
    "IntensityEffect=2",
    "",
    "[ColorEffects:Inactive]",
    "ChangeSelectionColor=true",
    `Color=${muted}`,
    "ColorAmount=0.025",
    "ColorEffect=2",
    "ContrastAmount=0.1",
    "ContrastEffect=2",
    "Enable=false",
    "IntensityAmount=0",
    "IntensityEffect=0",
    "",
    sections.join("\n\n"),
    ""
  ].join("\n");
}

for (const variant of ["dark", "light"]) {
  const tokens = JSON.parse(await readFile(resolve("tokens", variant + ".json"), "utf8"));
  const dirRoot = resolve("dist", "IRIQODE-" + variant);

  // GTK 3 and GTK 4 application theme layers.
  for (const gtk of ["3", "4"]) {
    const dir = resolve(dirRoot, "gtk-" + gtk + ".0");
    await mkdir(dir, { recursive: true });
    const template = await readFile(resolve("templates", "gtk" + gtk + ".css.tpl"), "utf8");
    if (gtk === "3") {
      const definitions = Object.entries(tokens.colors)
        .map(([key, value]) => `@define-color ${key} ${value};`)
        .join("\n");
      await writeFile(resolve(dir, "colors.css"),
        `/* Generated from tokens/${variant}.json. Do not edit. */\n${definitions}\n`);
      await writeFile(resolve(dir, "gtk.css"), template);
    } else {
      const stylesheet = template.replace(/var\(--([a-zA-Z0-9_-]+)\)/g, (match, key) => {
        if (!tokens.colors[key]) throw new Error(`Missing GTK 4 color token: ${key}`);
        return tokens.colors[key];
      });
      if (stylesheet.includes("var(--")) throw new Error("Unresolved GTK 4 CSS token.");
      await writeFile(resolve(dir, "colors.css"),
        `/* GTK 4 colors are inlined in gtk.css from tokens/${variant}.json. */\n`);
      await writeFile(resolve(dir, "gtk.css"), stylesheet);
    }
  }

  // GTK user stylesheet for applications built on libadwaita.
  const adwTemplate = await readFile(resolve("templates", "libadwaita-compat.css.tpl"), "utf8");
  const adwStylesheet = adwTemplate.replace(/@@([a-z_]+)@@/g, (match, key) => {
    if (!tokens.colors[key]) throw new Error("Missing libadwaita color token: " + key);
    return tokens.colors[key];
  });
  if (adwStylesheet.includes("@@")) throw new Error("Unresolved libadwaita CSS token.");
  const adwDir = resolve(dirRoot, "gtk-4.0");
  await writeFile(resolve(adwDir, "iriqode-compat.css"), adwStylesheet);

  // GNOME Shell uses St CSS, not GTK CSS. Keep this override independent.
  const shellDir = resolve(dirRoot, "gnome-shell");
  await mkdir(shellDir, { recursive: true });
  const shellTemplate = await readFile(resolve("templates", "gnome-shell.css.tpl"), "utf8");
  const shellTokens = {
    ...tokens.colors,
    // Shell active states are neutral monochrome; application controls keep coral.
    shell_accent: variant === "dark" ? "#E8E8E8" : "#383838",
    shell_accent_text: variant === "dark" ? "#171717" : "#FFFFFF",
    shell_border: variant === "dark" ? "rgba(255, 255, 255, 0.18)" : "rgba(41, 41, 37, 0.20)",
    shell_border_subtle: variant === "dark" ? "rgba(255, 255, 255, 0.12)" : "rgba(41, 41, 37, 0.14)"
  };
  const shellStylesheet = shellTemplate.replace(/var\(--([a-zA-Z0-9_-]+)\)/g, (match, key) => {
    if (!shellTokens[key]) throw new Error(`Missing GNOME Shell token: ${key}`);
    return shellColor(shellTokens[key]);
  });
  if (shellStylesheet.includes("var(--")) throw new Error("Unresolved GNOME Shell CSS token.");
  await writeFile(resolve(shellDir, "gnome-shell.css"), shellStylesheet);

  // KDE Plasma 6: a KDE color scheme + a minimal Plasma Style that safely
  // falls back to Breeze's SVG geometry, while using IRIQODE's color roles.
  const kdeRoot = resolve(dirRoot, "kde");
  const colorSchemeName = variant === "dark" ? "IRIQODE-Dark" : "IRIQODE-Light";
  const plasmaStyleId = variant === "dark" ? "IRIQODE-Dark" : "IRIQODE-Light";
  const lookAndFeelId = variant === "dark"
    ? "com.icrmahin.iriqode.dark"
    : "com.icrmahin.iriqode.light";
  const colorScheme = kdeScheme(variant, tokens.colors);
  const plasmaColors = colorScheme.slice(colorScheme.indexOf("[Colors:Button]"));

  const colorSchemeDir = resolve(kdeRoot, "color-schemes");
  await mkdir(colorSchemeDir, { recursive: true });
  await writeFile(resolve(colorSchemeDir, colorSchemeName + ".colors"), colorScheme);

  const plasmaStyleDir = resolve(kdeRoot, "plasma", "desktoptheme", plasmaStyleId);
  await mkdir(plasmaStyleDir, { recursive: true });
  await writeFile(resolve(plasmaStyleDir, "metadata.json"), JSON.stringify({
    "KPlugin": {
      "Authors": [{ "Name": "A. Mahin" }],
      "Name": "IRIQODE " + (variant === "dark" ? "Dark" : "Light"),
      "Description": "IRIQODE colors for KDE Plasma widgets; Breeze provides unmodified fallback geometry.",
      "Id": plasmaStyleId,
      "Version": "0.4.0",
      "Category": "Plasma Style",
      "EnabledByDefault": true,
      "License": "All rights reserved",
      "Website": "https://github.com/icrmahin/irirqode-gtk"
    },
    "X-Plasma-API": "6.0"
  }, null, 2) + "\n");
  await writeFile(resolve(plasmaStyleDir, "plasmarc"),
    "[Settings]\nFallbackTheme=breeze\n");
  await writeFile(resolve(plasmaStyleDir, "colors"), plasmaColors);

  await writeFile(resolve(plasmaStyleDir, "metadata.desktop"), `[Desktop Entry]
Name=IRIQODE ${variant === "dark" ? "Dark" : "Light"}
Comment=IRIQODE Plasma widget colors with Breeze fallback geometry
X-KDE-PluginInfo-Name=${plasmaStyleId}
X-KDE-PluginInfo-Version=0.3.0
X-KDE-PluginInfo-License=All rights reserved
X-Plasma-API=5.0
`);


  const globalThemeDir = resolve(kdeRoot, "plasma", "look-and-feel", lookAndFeelId);
  const contentsDir = resolve(globalThemeDir, "contents");
  await mkdir(contentsDir, { recursive: true });
  await writeFile(resolve(globalThemeDir, "manifest.json"),
    JSON.stringify({ "KPackageStructure": "Plasma/LookAndFeel" }, null, 2) + "\n");
  await writeFile(resolve(globalThemeDir, "metadata.json"), JSON.stringify({
    "KPlugin": {
      "Authors": [{ "Name": "A. Mahin" }],
      "Name": "IRIQODE " + (variant === "dark" ? "Dark" : "Light"),
      "Description": "IRIQODE color scheme, Plasma Style, and icon theme for KDE Plasma 6.",
      "Id": lookAndFeelId,
      "Version": "0.4.0",
      "Category": "Global Theme",
      "EnabledByDefault": true,
      "License": "All rights reserved",
      "Website": "https://github.com/icrmahin/irirqode-gtk"
    }
  }, null, 2) + "\n");
  const defaults = [
    "[kdeglobals][General]",
    `ColorScheme=${colorSchemeName}`,
    "",
    "[kdeglobals][Icons]",
    "Theme=IRIQODE",
    "",
    "[kdeglobals][KDE]",
    "widgetStyle=Breeze",
    "",
    "[plasmarc][Theme]",
    `name=${plasmaStyleId}`,
    ""
  ].join("\n");
  await writeFile(resolve(contentsDir, "defaults"), defaults);
  await writeFile(resolve(contentsDir, "colors"), plasmaColors);

  await writeFile(resolve(dirRoot, "index.theme"), `[Desktop Entry]
Type=X-GNOME-Metatheme
Name=IRIQODE-${variant}
Comment=IRIQODE GTK, GNOME Shell and KDE Plasma theme
Encoding=UTF-8

[X-GNOME-Metatheme]
GtkTheme=IRIQODE-${variant}
IconTheme=IRIQODE
ShellTheme=IRIQODE-${variant}
`);
}

console.log("Built IRIQODE GTK 3/4, GNOME Shell, and KDE Plasma 5/6 themes (dark/light).");
