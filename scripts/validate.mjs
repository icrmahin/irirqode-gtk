import { readFile, access } from "node:fs/promises";
import { resolve } from "node:path";
import assert from "node:assert/strict";

const required = ["window_bg","view_bg","header_bg","panel_bg","surface_bg","text","text_muted","border","accent","focus","danger","warning","success","info"];
for (const variant of ["dark","light"]) {
  const tokens = JSON.parse(await readFile(resolve("tokens",variant+".json"),"utf8"));
  for (const key of required) assert.match(tokens.colors[key] ?? "", /^#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?$/, variant+": invalid "+key);
  for (const gtk of ["3","4"]) {
    const dir=resolve("dist","IRIQODE-"+variant,"gtk-"+gtk+".0");
    await access(resolve(dir,"gtk.css"));
    const css=await readFile(resolve(dir,"gtk.css"),"utf8");
    const colors=await readFile(resolve(dir,"colors.css"),"utf8");
    if (gtk === "3") {
      for (const key of required) assert.ok(colors.includes("@define-color "+key+" "), "GTK 3 missing "+key);
      assert.ok(css.includes('@import url("colors.css")'), "GTK 3 missing color import");
    } else {
      assert.ok(!/var\(--/.test(css), "GTK 4 output contains unresolved CSS variables");
    }
  }
  await access(resolve("dist","IRIQODE-"+variant,"index.theme"));
}
const spectral=JSON.parse(await readFile(resolve("tokens","spectral.json"),"utf8")).colors;
for (const [key,value] of Object.entries({keyword:"#A58BFF",function:"#72C9FF",string:"#E6A5C7",number:"#F2B879",type:"#64D9DC",coral:"#FF806B",comment:"#737C8D"})) assert.equal(spectral[key],value);
console.log("Validation passed: tokens, GTK 3/4 outputs, theme metadata, and protected syntax colors.");
