import { readFile, access } from "node:fs/promises";
import { resolve } from "node:path";
import assert from "node:assert/strict";

const required = ["window_bg","view_bg","header_bg","panel_bg","surface_bg","text","text_muted","border","accent","focus","danger","warning","success","info"];
for (const variant of ["dark","light"]) {
  const tokens = JSON.parse(await readFile(resolve("tokens",variant+".json"),"utf8"));
  for (const key of required) assert.match(tokens.colors[key] ?? "", /^#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?$/, variant+": invalid "+key);
  const root = resolve("dist","IRIQODE-"+variant);
  for (const gtk of ["3","4"]) {
    const dir=resolve(root,"gtk-"+gtk+".0");
    await access(resolve(dir,"gtk.css"));
    const css=await readFile(resolve(dir,"gtk.css"),"utf8");
    const colors=await readFile(resolve(dir,"colors.css"),"utf8");
    if (gtk === "3") {
      for (const key of required) assert.ok(colors.includes("@define-color "+key+" "), "GTK 3 missing "+key);
      assert.ok(css.includes('@import url("colors.css")'), "GTK 3 missing color import");
    } else {
      assert.ok(!css.includes("var(--"), "GTK 4 output contains unresolved CSS variables");
    }
  }
  const shellPath=resolve(root,"gnome-shell","gnome-shell.css");
  await access(shellPath);
  const shell=await readFile(shellPath,"utf8");
  for (const selector of ["#panel", "#overview", ".popup-menu-content", ".quick-settings", ".notification-banner", ".modal-dialog", ".osd-window", "#dash"]) {
    assert.ok(shell.includes(selector), "GNOME Shell theme missing selector "+selector);
  }
  assert.ok(!shell.includes("var(--"), "GNOME Shell output contains unresolved CSS variables");
  let braceDepth = 0;
  for (const char of shell) {
    if (char === "{") braceDepth++;
    if (char === "}") braceDepth--;
    assert.ok(braceDepth >= 0, "GNOME Shell CSS has an unmatched closing brace");
  }
  assert.equal(braceDepth, 0, "GNOME Shell CSS has unclosed rules");
  assert.equal((shell.match(/#[0-9a-f]{8}/gi) ?? []).length, 0, "GNOME Shell CSS should use rgba() for alpha colors");
  const metadata=await readFile(resolve(root,"index.theme"),"utf8");
  assert.ok(metadata.includes("GtkTheme=IRIQODE-"+variant), "GTK theme metadata missing");
  assert.ok(metadata.includes("ShellTheme=IRIQODE-"+variant), "Shell theme metadata missing");
  assert.ok(metadata.includes("IconTheme=IRIQODE"), "Icon theme metadata missing");
}
const spectral=JSON.parse(await readFile(resolve("tokens","spectral.json"),"utf8")).colors;
for (const [key,value] of Object.entries({keyword:"#A58BFF",function:"#72C9FF",string:"#E6A5C7",number:"#F2B879",type:"#64D9DC",coral:"#FF806B",comment:"#737C8D"})) assert.equal(spectral[key],value);
console.log("Validation passed: GTK 3/4, GNOME Shell, theme metadata, and protected syntax colors.");
