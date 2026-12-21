// Francy's design kit: the tokens, drawing helpers and components of the
// Francy UI, for drawing a Penpot file with @penpot/library.
//
//     import * as penpot from "@penpot/library";
//     import { createKit } from "../deps/francy/design/francy.mjs";
//
//     const kit = createKit(penpot, { iconsDir: "../deps/heroicons/optimized/24/outline" });
//     kit.ctx.addFile({ name: "My app" });
//     kit.addLibrary();
//     ...draw pages with kit.board, kit.navbar, kit.button...
//     await kit.write("my_app.penpot");
//
// Every function mirrors a Francy component (lib/francy) with the colours
// of assets/css/francy.css: when one changes, change the other.
// Each component returns the height it used, so screens can stack them.

import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

// The daisyUI themes in assets/css/francy.css, converted from OKLCH to sRGB.
const THEMES = {
  light: {
    "base-100": "#FAFAFA", "base-200": "#F4F4F5", "base-300": "#E4E4E7",
    content: "#18181B", muted: "#52525B", faint: "#A1A1AA",
    primary: "#FF6900", "primary-content": "#FFF7ED", "primary-soft": "#FFEDD5",
    error: "#E7000B", "error-soft": "#FEE2E2", border: "#D4D4D8", card: "#FFFFFF",
  },
  dark: {
    "base-100": "#2A303C", "base-200": "#222730", "base-300": "#1B1F26",
    content: "#ECF0FA", muted: "#B4BCCB", faint: "#7A8394",
    primary: "#605DFF", "primary-content": "#EEF0FF", "primary-soft": "#34375A",
    error: "#FF4B5C", "error-soft": "#4A2A33", border: "#3B4252", card: "#323946",
  },
};

const FONT = { family: "Inter", id: "gfont-inter" };
const TYPE = {
  title: { size: 18, weight: 600 }, heading: { size: 16, weight: 600 },
  body: { size: 15, weight: 400 }, label: { size: 15, weight: 500 },
  small: { size: 13, weight: 400 }, caption: { size: 12, weight: 400 },
  button: { size: 14, weight: 600 },
};

// Tailwind spacing (px) and daisyUI radii used by the app.
const RADIUS = { field: 4, box: 8, pill: 999 };

// Heroicons shown on the Foundations page: the ones Francy itself uses.
const ICON_NAMES = ["photo", "camera", "x-mark", "chevron-right", "chevron-down", "magnifying-glass", "computer-desktop", "sun", "moon", "check-circle", "exclamation-circle", "arrow-path", "check"];

export function createKit(penpot, { iconsDir }) {
  const ctx = penpot.createBuildContext();
  let theme = THEMES.light;
  const c = (name) => theme[name] ?? name;
  const fill = (color, opacity = 1) => [{ fillColor: c(color), fillOpacity: opacity }];
  const stroke = (color, width = 1, style = "solid") => [
    { strokeStyle: style, strokeAlignment: "inner", strokeWidth: width, strokeColor: c(color), strokeOpacity: 1 },
  ];
  const radius = (r) => ({ r1: r, r2: r, r3: r, r4: r });

  function rect(name, x, y, w, h, { color, line, dashed, r = 0, opacity } = {}) {
    ctx.addRect({
      name, x, y, width: w, height: h, ...radius(r),
      fills: color ? fill(color, opacity) : [],
      strokes: line ? stroke(line, 1, dashed ? "dashed" : "solid") : [],
    });
  }

  // Penpot keeps the text box it is given, so estimate Inter's width on the
  // generous side: a box a little too wide is invisible, one too narrow clips.
  const measure = (string, size, weight) =>
    [...string].reduce((w, ch) => w + (/[A-Z0-9×›→]/.test(ch) ? 0.68 : ch === " " ? 0.28 : /[il.,:'|]/.test(ch) ? 0.3 : 0.58), 0) *
    size * (weight >= 600 ? 1.06 : 1) + 6;

  function text(string, x, y, { style = "body", color = "content", align = "left", width } = {}) {
    const { size, weight } = TYPE[style];
    const span = {
      fontId: FONT.id, fontFamily: FONT.family, fontVariantId: String(weight),
      fontSize: String(size), fontWeight: String(weight), fontStyle: "normal",
      lineHeight: "1.4", letterSpacing: "0", textAlign: align,
      textDecoration: "none", textTransform: "none", textDirection: "ltr",
      fills: fill(color),
    };
    const w = width ?? Math.ceil(measure(string, size, weight));
    const lines = width ? Math.ceil(measure(string, size, weight) / width) : 1;
    ctx.addText({
      name: string.slice(0, 40), x, y, width: w, height: Math.ceil(size * 1.5) * lines,
      growType: width ? "auto-height" : "auto-width",
      content: {
        type: "root",
        children: [{ type: "paragraph-set", children: [{ type: "paragraph", ...span, children: [{ ...span, text: string }] }] }],
      },
    });
    return w;
  }

  // Shortens a string with "…" to fit `max` px, as the browser does in a select.
  function fit(string, max, style = "body") {
    const { size, weight } = TYPE[style];
    if (measure(string, size, weight) <= max) return string;
    let cut = string;
    while (cut.length > 1 && measure(cut + "…", size, weight) > max) cut = cut.slice(0, -1);
    return cut.trimEnd() + "…";
  }

  function group(name, draw) {
    ctx.addGroup({ name });
    draw();
    ctx.closeGroup();
  }

  function board(name, x, y, w, h, draw, { color = "base-100", r = 0, clip = true } = {}) {
    ctx.addBoard({ name, x, y, width: w, height: h, ...radius(r), fills: color ? fill(color) : [], showContent: !clip });
    draw();
    ctx.closeBoard();
  }

  // Switches the colours the drawing functions use: "light", "dark" or a palette.
  function setTheme(nameOrPalette) {
    theme = typeof nameOrPalette === "string" ? THEMES[nameOrPalette] : nameOrPalette;
  }

  // Rewrites an SVG path (any commands, absolute or relative) as absolute
  // M/L/C/Q/A/Z commands, scaled by `scale` and moved by (dx, dy).
  function transformPath(d, scale, dx, dy) {
    const tokens = d.match(/[a-zA-Z]|-?(?:\d+\.?\d*|\.\d+)(?:e[-+]?\d+)?/gi);
    const arity = { m: 2, l: 2, h: 1, v: 1, c: 6, s: 4, q: 4, t: 2, a: 7, z: 0 };
    const P = (x, y) => `${+(x * scale + dx).toFixed(3)} ${+(y * scale + dy).toFixed(3)}`;
    const out = [];
    let cx = 0, cy = 0, sx = 0, sy = 0, cmd = null, prevCtrl = null, prevCmd = null;
    for (let i = 0; i < tokens.length; ) {
      if (/[a-z]/i.test(tokens[i])) cmd = tokens[i++];
      const lower = cmd.toLowerCase();
      const rel = cmd !== cmd.toUpperCase();
      if (lower === "z") { out.push("Z"); cx = sx; cy = sy; prevCmd = "z"; continue; }
      const a = tokens.slice(i, i + arity[lower]).map(Number);
      i += arity[lower];
      const ox = rel ? cx : 0, oy = rel ? cy : 0;
      let ctrl = null;
      switch (lower) {
        case "m": cx = a[0] + ox; cy = a[1] + oy; sx = cx; sy = cy; out.push("M " + P(cx, cy)); cmd = rel ? "l" : "L"; break;
        case "l": cx = a[0] + ox; cy = a[1] + oy; out.push("L " + P(cx, cy)); break;
        case "h": cx = a[0] + ox; out.push("L " + P(cx, cy)); break;
        case "v": cy = a[0] + (rel ? cy : 0); out.push("L " + P(cx, cy)); break;
        case "c": {
          const [x1, y1, x2, y2, x, y] = [a[0] + ox, a[1] + oy, a[2] + ox, a[3] + oy, a[4] + ox, a[5] + oy];
          out.push(`C ${P(x1, y1)} ${P(x2, y2)} ${P(x, y)}`); ctrl = [x2, y2]; cx = x; cy = y; break;
        }
        case "s": {
          const [x1, y1] = prevCtrl && /[cs]/.test(prevCmd) ? [2 * cx - prevCtrl[0], 2 * cy - prevCtrl[1]] : [cx, cy];
          const [x2, y2, x, y] = [a[0] + ox, a[1] + oy, a[2] + ox, a[3] + oy];
          out.push(`C ${P(x1, y1)} ${P(x2, y2)} ${P(x, y)}`); ctrl = [x2, y2]; cx = x; cy = y; break;
        }
        case "q": {
          const [x1, y1, x, y] = [a[0] + ox, a[1] + oy, a[2] + ox, a[3] + oy];
          out.push(`Q ${P(x1, y1)} ${P(x, y)}`); ctrl = [x1, y1]; cx = x; cy = y; break;
        }
        case "t": {
          const [x1, y1] = prevCtrl && /[qt]/.test(prevCmd) ? [2 * cx - prevCtrl[0], 2 * cy - prevCtrl[1]] : [cx, cy];
          const [x, y] = [a[0] + ox, a[1] + oy];
          out.push(`Q ${P(x1, y1)} ${P(x, y)}`); ctrl = [x1, y1]; cx = x; cy = y; break;
        }
        case "a": {
          const [x, y] = [a[5] + ox, a[6] + oy];
          out.push(`A ${+(a[0] * scale).toFixed(3)} ${+(a[1] * scale).toFixed(3)} ${a[2]} ${a[3]} ${a[4]} ${P(x, y)}`); cx = x; cy = y; break;
        }
      }
      prevCtrl = ctrl; prevCmd = lower;
    }
    return out.join(" ");
  }

  const iconCache = {};
  function icon(name, x, y, size = 20, color = "muted") {
    const svg = (iconCache[name] ??= readFileSync(join(iconsDir, `${name}.svg`), "utf8"));
    const paths = [...svg.matchAll(/ d="([^"]+)"/g)].map((m) => m[1]);
    const scale = size / 24;
    group(`icon / ${name}`, () => {
      for (const d of paths) {
        ctx.addPath({
          name: name, x, y, width: size, height: size,
          content: transformPath(d, scale, x, y), fills: [],
          strokes: [{ strokeStyle: "solid", strokeAlignment: "center", strokeWidth: 1.5 * scale, strokeColor: c(color), strokeOpacity: 1, strokeCapStart: "round", strokeCapEnd: "round" }],
        });
      }
    });
  }

  // Francy.Layouts.shell/1's navbar: icon and name, links, theme toggle. On
  // phones the toggle is left out when there are links, as in the app.
  function navbar(x, y, w, { mobile, name, iconName, links = [] }) {
    group("Navbar", () => {
      rect("navbar", x, y, w, 64, { color: "base-100" });
      rect("divider", x, y + 63, w, 1, { color: "base-300" });
      let nx = x + 16;
      if (iconName) { icon(iconName, nx, y + 20, 24, "primary"); nx += 32; }
      text(name, nx, y + 20, { style: "title" });
      const toggle = !(mobile && links.length);
      let right = x + w - (toggle ? 136 : 16);
      for (const label of [...links].reverse()) {
        right -= measure(label, TYPE.body.size, 400) + 8;
        text(label, right, y + 22, { style: "body" });
        right -= 12;
      }
      if (toggle) themeToggle(x + w - 120, y + 16);
    });
    return 64;
  }

  function themeToggle(x, y) {
    group("Theme toggle", () => {
      rect("track", x, y, 104, 32, { color: "base-300", r: RADIUS.pill });
      rect("thumb", x + 2, y + 2, 34, 28, { color: "base-100", r: RADIUS.pill });
      icon("computer-desktop", x + 11, y + 8, 16);
      icon("sun", x + 44, y + 8, 16);
      icon("moon", x + 78, y + 8, 16);
    });
  }

  function header(x, y, title, subtitle, width) {
    const lines = subtitle && width ? Math.ceil(measure(subtitle, TYPE.small.size, 400) / width) : 1;
    group(`Header / ${title}`, () => {
      text(title, x, y, { style: "title" });
      if (subtitle) text(subtitle, x, y + 28, { style: "small", color: "muted", width });
    });
    return subtitle ? 36 + 20 * lines : 32;
  }

  function input(x, y, w, { label, value, placeholder, select, lines = 1, iconName } = {}) {
    const top = label ? 22 : 0;
    const h = lines > 1 ? 24 * lines + 16 : 40;
    group(`Field / ${label ?? placeholder ?? value}`, () => {
      if (label) text(label, x, y, { style: "caption", color: "muted" });
      rect("field", x, y + top, w, h, { color: "base-100", line: "border", r: RADIUS.field });
      let tx = x + 12;
      if (iconName) { icon(iconName, x + 12, y + top + 10, 20, "faint"); tx += 28; }
      if (value) text(fit(value, x + w - tx - (select ? 36 : 12)), tx, y + top + 9, { style: "body" });
      else if (placeholder) text(placeholder, tx, y + top + 9, { style: "body", color: "faint" });
      if (select) icon("chevron-down", x + w - 28, y + top + 12, 16, "content");
    });
    return top + h;
  }

  function button(x, y, w, label, { variant = "primary", iconName, h = 40 } = {}) {
    const styles = {
      primary: ["primary", "primary-content"], soft: ["primary-soft", "primary"],
      error: ["error-soft", "error"], plain: ["base-200", "content"],
    };
    const [bg, fg] = styles[variant];
    group(`Button / ${label}`, () => {
      rect("button", x, y, w, h, { color: bg, r: RADIUS.field });
      const ty = y + (h - 20) / 2;
      if (!iconName) {
        text(label, x, ty, { style: "button", color: fg, width: w, align: "center" });
      } else {
        // Icon and label centred together.
        const lw = measure(label, TYPE.button.size, 600);
        const start = x + (w - (lw + 22)) / 2;
        icon(iconName, start, y + (h - 16) / 2, 16, fg);
        text(label, start + 22, ty, { style: "button", color: fg });
      }
    });
    return h;
  }

  function badge(x, y, label, { size = "sm" } = {}) {
    const w = measure(label, 12, 400) + 14;
    group(`Badge / ${label}`, () => {
      rect("badge", x, y, w, size === "sm" ? 20 : 24, { color: "base-300", r: RADIUS.pill, opacity: 0.6 });
      text(label, x + 7, y + 2, { style: "caption" });
    });
    return w;
  }

  // A square picture (`photo`: its [background, subject] colours) or, when
  // there is none, the placeholder with an icon, as Francy.Components.thumb/1.
  function thumb(x, y, photo, { size = 56, iconName = "photo", name = "photo" } = {}) {
    group(`Thumbnail / ${photo ? name : "none"}`, () => {
      if (photo) {
        const [bg, fg] = photo;
        board(`photo / ${name}`, x, y, size, size, () => {
          rect("subject", x + size * 0.3, y + size * 0.3, size * 0.9, size * 0.42, { color: fg });
        }, { color: bg, r: RADIUS.box });
      } else {
        rect("placeholder", x, y, size, size, { color: "base-300", r: RADIUS.box });
        icon(iconName, x + (size - 24) / 2, y + (size - 24) / 2, 24, "faint");
      }
    });
  }

  function list(name, x, y, w, rows, draw, rowHeight = 88) {
    const h = rows.length * rowHeight + 16;
    group(name, () => {
      rect("list", x, y, w, h, { color: "base-200", r: RADIUS.box });
      rows.forEach((row, i) => draw(row, y + 8 + i * rowHeight, i === rows.length - 1));
    });
    return h;
  }

  // Francy.Components.checkbox_group/1: a legend, then the options in rows
  // that wrap. `options` are [label, checked] pairs.
  function checkboxGroup(x, y, w, label, options) {
    let cx = x, cy = y + 22;
    group(`Checkbox group / ${label}`, () => {
      text(label, x, y, { style: "caption", color: "muted" });
      for (const [name, checked] of options) {
        const ow = 16 + 8 + measure(name, TYPE.body.size, 400);
        if (cx > x && cx + ow > x + w) { cx = x; cy += 28; }
        group(`Checkbox / ${name}`, () => {
          if (checked) {
            rect("box", cx, cy + 2, 16, 16, { color: "primary", r: 4 });
            icon("check", cx + 2, cy + 4, 12, "primary-content");
          } else {
            rect("box", cx, cy + 2, 16, 16, { color: "base-100", line: "border", r: 4 });
          }
          text(name, cx + 24, cy, { style: "body" });
        });
        cx += ow + 16;
      }
    });
    return cy + 20 - y;
  }

  function card(name, x, y, w, h, draw) {
    group(name, () => {
      rect("card", x, y, w, h, { color: "base-200", r: RADIUS.box });
      draw(x + 16, y + 16, w - 32);
    });
    return h;
  }

  function photoPicker(x, y, w, label = "Photos (optional)", hint = "Take or choose photos, or drop them here") {
    group("Photo picker", () => {
      text(label, x, y, { style: "caption", color: "muted" });
      rect("drop zone", x, y + 22, w, 56, { line: "border", dashed: true, r: RADIUS.box });
      icon("camera", x + 16, y + 38, 24, "faint");
      text(hint, x + 52, y + 40, { style: "small", color: "muted" });
    });
    return 78;
  }

  function breadcrumb(x, y, parts) {
    group("Breadcrumb", () => {
      let cx = x;
      parts.forEach((part, i) => {
        cx += text(part, cx, y, { style: "small" });
        if (i < parts.length - 1) { icon("chevron-right", cx + 6, y + 3, 12, "faint"); cx += 24; }
      });
    });
    return 24;
  }

  function flash(x, y, w, message) {
    group("Flash / info", () => {
      rect("flash", x, y, w, 48, { color: "card", line: "base-300", r: RADIUS.box });
      rect("accent", x, y, 4, 48, { color: "primary", r: 2 });
      text(message, x + 16, y + 13, { style: "small" });
    });
    return 48;
  }

  // The file's library: both themes' colours and the type scale.
  function addLibrary() {
  for (const [name, hex] of Object.entries(THEMES.light)) ctx.addLibraryColor({ name, path: "Light", color: hex, opacity: 1 });
  for (const [name, hex] of Object.entries(THEMES.dark)) ctx.addLibraryColor({ name, path: "Dark", color: hex, opacity: 1 });
  for (const [name, { size, weight }] of Object.entries(TYPE)) {
    ctx.addLibraryTypography({
      name, path: "Inter", fontId: FONT.id, fontFamily: FONT.family, fontVariantId: String(weight),
      fontSize: String(size), fontWeight: String(weight), fontStyle: "normal",
      lineHeight: "1.4", letterSpacing: "0", textTransform: "none",
    });
  }
  }

  // The Foundations page: colours, type, icons, spacing and radius.
  function drawFoundations({ sample = "The quick brown fox jumps over the lazy dog", iconNames = ICON_NAMES } = {}) {
  ctx.addPage({ name: "Foundations" });
  let fx = 0;
  for (const [name, palette] of Object.entries(THEMES)) {
    theme = palette;
    const entries = Object.entries(palette);
    board(`Colours / ${name}`, fx, 0, 560, 64 + Math.ceil(entries.length / 4) * 112, () => {
      text(`Colours · ${name}`, fx + 24, 20, { style: "heading" });
      entries.forEach(([token, hex], i) => {
        const sx = fx + 24 + (i % 4) * 132, sy = 64 + Math.floor(i / 4) * 112;
        rect(token, sx, sy, 116, 56, { color: hex, line: "base-300", r: RADIUS.box });
        text(token, sx, sy + 62, { style: "caption" });
        text(hex, sx, sy + 80, { style: "caption", color: "muted" });
      });
    }, { color: "base-100", r: RADIUS.box });
    fx += 600;
  }
  theme = THEMES.light;
  board("Type", 0, 520, 560, 64 + Object.keys(TYPE).length * 44, () => {
    text("Type · Inter", 24, 540, { style: "heading" });
    Object.entries(TYPE).forEach(([name, { size, weight }], i) => {
      text(`${name} · ${size}/${weight}`, 24, 584 + i * 44, { style: "caption", color: "muted" });
      text(fit(sample, 330, name), 200, 580 + i * 44, { style: name });
    });
  }, { color: "base-100", r: RADIUS.box });
  const shownIcons = iconNames;
  board("Icons · Heroicons outline", 600, 520, 560, 64 + Math.ceil(shownIcons.length / 5) * 84, () => {
    text("Icons · Heroicons outline 24", 624, 540, { style: "heading" });
    shownIcons.forEach((name, i) => {
      const ix = 624 + (i % 5) * 104, iy = 584 + Math.floor(i / 5) * 84;
      icon(name, ix + 36, iy, 28, "content");
      text(name, ix, iy + 40, { style: "caption", color: "muted", width: 100, align: "center" });
    });
  }, { color: "base-100", r: RADIUS.box });
  board("Spacing and radius", 0, 960, 1160, 200, () => {
    text("Spacing (Tailwind) and radius (daisyUI)", 24, 980, { style: "heading" });
    [4, 8, 12, 16, 24, 32, 48].forEach((s, i) => {
      rect(`space ${s}`, 24 + i * 72, 1040 - s / 2 + 24, s, s, { color: "primary" });
      text(`${s}`, 24 + i * 72, 1100, { style: "caption", color: "muted" });
    });
    Object.entries(RADIUS).forEach(([name, r], i) => {
      rect(`radius ${name}`, 620 + i * 160, 1030, 120, 56, { color: "base-200", line: "border", r: Math.min(r, 28) });
      text(`${name} · ${r === 999 ? "full" : r + "px"}`, 620 + i * 160, 1100, { style: "caption", color: "muted" });
    });
  }, { color: "base-100", r: RADIUS.box });
  ctx.closePage();
  }

  async function write(path) {
    ctx.closeFile();
    writeFileSync(path, await penpot.exportAsBytes(ctx));
    console.log(`Wrote ${path}`);
  }

  return {
    ctx, THEMES, TYPE, RADIUS, c, setTheme, measure, fit,
    rect, text, group, board, icon,
    navbar, themeToggle, header, input, button, badge, thumb, list, card, checkboxGroup, photoPicker, breadcrumb, flash,
    addLibrary, drawFoundations, write,
  };
}
