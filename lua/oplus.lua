-- Public entry point.
--
-- Built-in frontends are registered here; external languages register
-- through `oplus.frontends` exactly the same way. No language is special.

local frontends = require("oplus.frontends")

frontends.register("latex", require("oplus.latex_ts"))
frontends.register("typst", require("oplus.typst"))

local render = require("oplus.render")

return {
  render = render.render,
  parse_math_node = render.parse_math_node,
  frontends = frontends,
  ascii = require("oplus.ascii"),
  grid = require("oplus.grid"),
  symbols = require("oplus.symbols"),
  utf8 = require("oplus.utf8"),
  latex = require("oplus.latex"),
}
