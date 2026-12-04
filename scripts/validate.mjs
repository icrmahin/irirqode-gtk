import { readFile, access } from "node:fs/promises";
import { resolve } from "node:path";
import assert from "node:assert/strict";

const required = ["window_bg","view_bg","header_bg","panel_bg","surface_bg","text","text_secondary","text_muted","text_disabled","border","border_subtle","border_strong","accent","accent_hover","accent_text","focus","danger","warning","success","info","link"];
const backgrounds = ["window_bg","view_bg","header_bg","panel_bg","surface_bg","surface_alt","surface_hover","surface_active"];

function luminance(hex) {
  const rgb = hex.slice(1).match(/../g).map(channel => parseInt(channel, 16) / 255);
  const linear = value => value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4;
  const [r,g,b] = rgb.map(linear);
  return 0.2126*r + 0.7152*g + 0.0722*b;
}
function contrast(a,b) {
  const values = [luminance(a), luminance(b)].sort((x,y) => y-x);
  return (values[0] + 0.05) / (values[1] + 0.05);
}
function assertBalancedCss(css, label) {
  let depth = 0;
  for (const char of css) {
    if (char === "{") depth++;
    if (char === "}") depth--;
    assert.ok(depth >= 0, label + ": unmatched closing brace");
  }
  assert.equal(depth, 0, label + ": unclosed CSS rule");
}

for (const variant of ["dark","light"]) {
  const tokens = JSON.parse(await readFile(resolve("tokens",variant+".json"),"utf8"));
  for (const key of required) {
    assert.match(tokens.colors[key] ?? "", /^#[0-9A-Fa-f]{6}$/, variant+": invalid or missing "+key);
  }
  for (const fg of ["text","text_secondary","text_muted","text_disabled"]) {
    for (const bg of backgrounds) {
      const ratio = contrast(tokens.colors[fg], tokens.colors[bg]);
      assert.ok(ratio >= 4.5, variant+": "+fg+" on "+bg+" contrast is "+ratio.toFixed(2)+":1");
    }
  }
  assert.ok(contrast(tokens.colors.accent_text,tokens.colors.accent) >= 4.5, variant+": accent foreground is not readable");
  assert.ok(contrast(tokens.colors.accent_text,tokens.colors.accent_hover) >= 4.5, variant+": accent hover foreground is not readable");

  const root = resolve("dist","IRIQODE-"+variant);
  const graphiteLicense=resolve(root,"Graphite-LICENSE.txt");
  await access(graphiteLicense);
  const graphiteLicenseText=await readFile(graphiteLicense,"utf8");
  assert.ok(graphiteLicenseText.includes("GNU GENERAL PUBLIC LICENSE"), "Graphite license attribution is missing");
  for (const gtk of ["3","4"]) {
    const gtkRoot=resolve(root,"gtk-"+gtk+".0");
    const css=await readFile(resolve(gtkRoot,"gtk.css"),"utf8");
    assert.ok(css.length > 20000, "GTK "+gtk+" output must include the complete Graphite component implementation");
    assert.ok(css.includes("checkbutton") && css.includes("scrollbar"), "GTK "+gtk+" Graphite widget coverage is missing");
    await access(resolve(gtkRoot,"assets","scale-horz-marks-after-slider.png"));
    await access(resolve(gtkRoot,"assets","scale-horz-marks-after-slider-dark.png"));
  }
  const adwPath=resolve(root,"gtk-4.0","iriqode-compat.css");
  await access(adwPath);
  const adw=await readFile(adwPath,"utf8");
  for (const colorName of ["--accent-bg-color","--accent-fg-color","--window-bg-color","--window-fg-color","--view-bg-color","--view-fg-color","--headerbar-bg-color","--sidebar-bg-color","--card-bg-color","--popover-bg-color","--dialog-bg-color"]) {
    assert.ok(adw.includes(colorName+":"), "libadwaita override missing "+colorName);
  }
  assert.ok(!adw.includes("@@"), "libadwaita output contains unresolved tokens");

  for (const gtk of ["3","4"]) {
    const dir=resolve(root,"gtk-"+gtk+".0");
    await access(resolve(dir,"gtk.css"));
    const css=await readFile(resolve(dir,"gtk.css"),"utf8");
    const colors=await readFile(resolve(dir,"colors.css"),"utf8");
    assertBalancedCss(css, "GTK "+gtk+" "+variant);
    if (gtk === "4") {
      // Graphite uses the public libadwaita accent-bg variable in a small number of GTK 4 app selectors.
      assert.ok(!/var\(--(?!accent-bg-color\b)[a-zA-Z0-9_-]+\)/.test(css), "GTK 4 output contains an unresolved IRIQODE CSS token");
    }
    assert.ok(!/#(?:[0-9a-f]{8})\b/i.test(css), "GTK "+gtk+" output contains ambiguous eight-digit hex colors");
    if (gtk === "3") {
      for (const key of required) assert.ok(colors.includes("@define-color "+key+" "), "GTK 3 missing "+key);
      assert.ok(css.includes('@import url("colors.css")'), "GTK 3 missing color import");
    }
  }

  const shellPath=resolve(root,"gnome-shell","gnome-shell.css");
  await access(shellPath);
  const shell=await readFile(shellPath,"utf8");
  assertBalancedCss(shell, "GNOME Shell "+variant);
  for (const selector of ["#panel",".popup-menu-content",".quick-settings",".quick-settings-grid",".quick-toggle-has-menu .quick-toggle-menu-button",".quick-menu-toggle .quick-toggle-arrow","#overview",".search-entry","#dash",".notification-banner"]) {
    assert.ok(shell.includes(selector), "GNOME Shell theme missing selector "+selector);
  }
  assert.ok(!shell.includes("var(--"), "GNOME Shell output contains unresolved CSS variables");
  assert.ok(shell.includes("color: rgb("), "GNOME Shell primary text must be emitted as a solid color");
  assert.ok(shell.includes("font-size: 10pt"), "GNOME Shell compact typography is missing");
  assert.ok(shell.includes("spacing-rows: 6px"), "GNOME Quick Settings compact grid spacing is missing");
  assert.ok(shell.includes("height: 32px"), "GNOME panel alignment height is missing");
  assert.ok(shell.includes("min-height: 40px"), "GNOME Quick Settings tile alignment is missing");
  assert.ok(!shell.includes("var(--accent)"), "GNOME Shell must not use the coral application accent token");
  if (variant === "dark") {
    assert.ok(shell.includes("rgb(232, 232, 232)"), "Dark Shell active accent must be monochrome light gray");
    assert.ok(shell.includes("rgb(23, 23, 23)"), "Dark Shell active foreground must be monochrome dark");
  } else {
    assert.ok(shell.includes("rgb(56, 56, 56)"), "Light Shell active accent must be monochrome dark gray");
    assert.ok(shell.includes("rgb(255, 255, 255)"), "Light Shell active foreground must be white");
  }

  const metadata=await readFile(resolve(root,"index.theme"),"utf8");
  assert.ok(metadata.includes("GtkTheme=IRIQODE-"+variant), "GTK theme metadata missing");
  assert.ok(metadata.includes("ShellTheme=IRIQODE-"+variant), "Shell theme metadata missing");
  assert.ok(metadata.includes("IconTheme=IRIQODE"), "Icon theme metadata missing");

  const kdeRoot=resolve(root,"kde");
  const colorSchemeName=variant==="dark"?"IRIQODE-Dark":"IRIQODE-Light";
  const colorScheme=await readFile(resolve(kdeRoot,"color-schemes",colorSchemeName+".colors"),"utf8");
  for (const section of ["[Colors:Window]","[Colors:View]","[Colors:Button]","[Colors:Selection]","[Colors:Header]","[Colors:Tooltip]","[Colors:Complementary]","[WM]"]) {
    assert.ok(colorScheme.includes(section), "KDE color scheme missing "+section);
  }
  assert.ok(colorScheme.includes("ColorScheme="+colorSchemeName), "KDE color scheme name missing");

  const styleId=colorSchemeName;
  const styleRoot=resolve(kdeRoot,"plasma","desktoptheme",styleId);
  const styleMeta=JSON.parse(await readFile(resolve(styleRoot,"metadata.json"),"utf8"));
  assert.equal(styleMeta["KPlugin"]?.Id,styleId,"KDE Plasma Style ID must match its directory");
  assert.equal(styleMeta["X-Plasma-API"],"6.0","KDE Plasma Style must target Plasma 6");
  assert.ok((await readFile(resolve(styleRoot,"plasmarc"),"utf8")).includes("FallbackTheme=breeze"),"KDE Plasma Style must use Breeze fallback geometry");
  assert.ok((await readFile(resolve(styleRoot,"colors"),"utf8")).includes("[Colors:Window]"),"KDE Plasma Style colors file missing");
  const plasmaColors=await readFile(resolve(styleRoot,"colors"),"utf8");
  assert.ok(!plasmaColors.includes("[ColorEffects:Disabled]"),"Plasma Style colors must not embed global ColorEffects sections");
  const plasma5Meta=await readFile(resolve(styleRoot,"metadata.desktop"),"utf8");
  assert.ok(plasma5Meta.includes("X-KDE-PluginInfo-Name="+styleId),"KDE Plasma 5 style metadata missing");
  assert.ok(plasma5Meta.includes("X-Plasma-API=5.0"),"KDE Plasma 5 API metadata missing");

  const globalId=variant==="dark"?"com.icrmahin.iriqode.dark":"com.icrmahin.iriqode.light";
  const globalRoot=resolve(kdeRoot,"plasma","look-and-feel",globalId);
  const manifest=JSON.parse(await readFile(resolve(globalRoot,"manifest.json"),"utf8"));
  const globalMeta=JSON.parse(await readFile(resolve(globalRoot,"metadata.json"),"utf8"));
  const defaults=await readFile(resolve(globalRoot,"contents","defaults"),"utf8");
  assert.equal(manifest.KPackageStructure,"Plasma/LookAndFeel","KDE Plasma 6 global theme package structure missing");
  assert.equal(globalMeta.KPlugin.Id,globalId,"KDE Global Theme ID mismatch");
  assert.ok(defaults.includes("ColorScheme="+colorSchemeName),"KDE Global Theme does not select IRIQODE colors");
  assert.ok(defaults.includes("Theme=IRIQODE"),"KDE Global Theme does not select the IRIQODE icon theme");
  assert.ok(defaults.includes("name="+styleId),"KDE Global Theme does not select the IRIQODE Plasma Style");
}

const spectral=JSON.parse(await readFile(resolve("tokens","spectral.json"),"utf8")).colors;
for (const [key,value] of Object.entries({keyword:"#A58BFF",function:"#72C9FF",string:"#E6A5C7",number:"#F2B879",type:"#64D9DC",coral:"#FF806B",comment:"#737C8D"})) assert.equal(spectral[key],value);
console.log("Validation passed: contrast, GTK 3/4, GNOME Shell, KDE Plasma 5/6 packages, and protected IRIQODE syntax colors.");
