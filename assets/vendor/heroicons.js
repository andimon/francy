// A Tailwind plugin that makes "hero-<name>" classes for Francy.CoreComponents.icon/1.
// The icons come from the heroicons dependency of Francy, found in the app's deps/
// (on NODE_PATH, which each app's Tailwind config sets) or next to Francy itself.
const plugin = require("tailwindcss/plugin")
const fs = require("fs")
const path = require("path")

const candidates = [
  ...(process.env.NODE_PATH || "").split(path.delimiter).filter(Boolean),
  path.join(__dirname, "../../.."),      // deps/francy/assets/vendor -> deps
  path.join(__dirname, "../../deps")     // Francy's own checkout
].map((dir) => path.join(dir, "heroicons/optimized"))

const iconsDir = candidates.find((dir) => fs.existsSync(dir))
if (!iconsDir) throw new Error(`Francy: heroicons not found in ${candidates.join(", ")}`)

module.exports = plugin(function({matchComponents, theme}) {
  let values = {}
  let icons = [
    ["", "/24/outline"],
    ["-solid", "/24/solid"],
    ["-mini", "/20/solid"],
    ["-micro", "/16/solid"]
  ]
  icons.forEach(([suffix, dir]) => {
    fs.readdirSync(path.join(iconsDir, dir)).forEach(file => {
      let name = path.basename(file, ".svg") + suffix
      values[name] = {name, fullPath: path.join(iconsDir, dir, file)}
    })
  })
  matchComponents({
    "hero": ({name, fullPath}) => {
      let content = fs.readFileSync(fullPath).toString().replace(/\r?\n|\r/g, "")
      content = encodeURIComponent(content)
      let size = theme("spacing.6")
      if (name.endsWith("-mini")) {
        size = theme("spacing.5")
      } else if (name.endsWith("-micro")) {
        size = theme("spacing.4")
      }
      return {
        [`--hero-${name}`]: `url('data:image/svg+xml;utf8,${content}')`,
        "-webkit-mask": `var(--hero-${name})`,
        "mask": `var(--hero-${name})`,
        "mask-repeat": "no-repeat",
        "background-color": "currentColor",
        "vertical-align": "middle",
        "display": "inline-block",
        "width": size,
        "height": size
      }
    }
  }, {values})
})
