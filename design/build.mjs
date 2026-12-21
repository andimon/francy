// Builds francy.penpot: the Francy UI kit as a Penpot file, with every
// shared component in both themes and the foundations they use.
//
//     mix deps.get && cd design && npm install && npm run build
//
// Then in Penpot: Projects › Import › francy.penpot.

import * as penpot from "@penpot/library";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { createKit } from "./francy.mjs";

const HERE = dirname(fileURLToPath(import.meta.url));
const kit = createKit(penpot, { iconsDir: join(HERE, "..", "deps", "heroicons", "optimized", "24", "outline") });
const { ctx, board, text, input, button, badge, thumb, breadcrumb, photoPicker, flash, themeToggle, navbar, header, list, RADIUS } = kit;

ctx.addFile({ name: "Francy" });
kit.addLibrary();

// Components, once per theme, side by side.
ctx.addPage({ name: "Components" });
const COL = 440;
const LINKS = ["Today", "Week", "Settings"];

for (const [themeName, x] of [["light", 0], ["dark", 1880]]) {
  kit.setTheme(themeName);
  let y = 0;
  const part = (name, h, draw) => {
    board(`${name} / ${themeName}`, x, y, COL, h + 48, () => draw(x + 24, y + 24, COL - 48), { color: "base-100", r: RADIUS.box });
    y += h + 48 + 40;
  };
  part("Header", 56, (px, py) => header(px, py, "Page title", "A sentence under the title."));
  part("Buttons", 184, (px, py, w) => {
    button(px, py, w, "Primary");
    button(px, py + 48, w, "Soft, with an icon", { variant: "soft", iconName: "magnifying-glass" });
    button(px, py + 96, w, "Delete", { variant: "error" });
    button(px, py + 144, 72, "Save");
  });
  part("Fields", 286, (px, py, w) => {
    let yy = py;
    yy += input(px, yy, w, { placeholder: "Search", iconName: "magnifying-glass" }) + 16;
    yy += input(px, yy, w, { label: "Name", placeholder: "e.g. Example" }) + 16;
    yy += input(px, yy, w, { label: "Choice", value: "First option", select: true }) + 16;
    input(px, yy, w, { label: "Notes (optional)", lines: 2 });
  });
  part("Photo picker", 78, (px, py, w) => photoPicker(px, py, w));
  part("Thumbnails", 56, (px, py) => {
    thumb(px, py, ["#466EA0", "#F0B43C"], { name: "blue" });
    thumb(px + 72, py, ["#963C46", "#FADC78"], { name: "red" });
    thumb(px + 144, py, null);
  });
  part("Badges", 24, (px, py) => { let bx = px; for (const l of ["× 12", "1 item", "3 items"]) bx += badge(bx, py, l) + 8; });
  part("Breadcrumb", 24, (px, py) => breadcrumb(px, py, ["Home", "Section", "Page"]));
  part("List", 3 * 56 + 16, (px, py, w) => list("List", px, py, w, ["First row", "Second row", "Third row"], (row, ry, last) => {
    text(row, px + 16, ry + 16, { style: "label" });
    if (!last) kit.rect("divider", px + 8, ry + 55, w - 16, 1, { color: "base-300" });
  }, 56));
  part("List, empty", 56, (px, py, w) => list("List / empty", px, py, w, ["No rows yet."], (row, ry) => {
    text(row, px + 16, ry + 10, { style: "body", color: "muted" });
  }, 40));
  part("Checkbox group", 42, (px, py, w) => kit.checkboxGroup(px, py, w, "Days", [["Mon", false], ["Tue", false], ["Wed", false], ["Sat", true], ["Sun", true]]));
  part("Flash", 48, (px, py, w) => flash(px, py, w, "Saved."));
  part("Theme toggle", 32, (px, py) => themeToggle(px, py));

  // The navbar of Francy.Layouts.shell/1, with and without links.
  const nx = x + COL + 40;
  board(`Navbar / mobile / ${themeName}`, nx, 0, 390, 64, () => navbar(nx, 0, 390, { mobile: true, name: "App", iconName: "photo", links: LINKS.slice(0, 2) }));
  board(`Navbar / mobile, no links / ${themeName}`, nx, 104, 390, 64, () => navbar(nx, 104, 390, { mobile: true, name: "App" }));
  board(`Navbar / desktop / ${themeName}`, nx, 208, 1280, 64, () => navbar(nx, 208, 1280, { mobile: false, name: "App", iconName: "photo", links: LINKS }));
}
ctx.closePage();

kit.setTheme("light");
kit.drawFoundations();

await kit.write(join(HERE, "francy.penpot"));
