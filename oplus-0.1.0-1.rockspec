rockspec_format = "3.0"
package = "oplus"
version = "0.1.0-1"

source = {
  url = "git+https://example.invalid/oplus.git",
  tag = "v0.1.0",
}

description = {
  summary = "Turn tree-sitter math trees into 2D character art",
  detailed = [[
A standalone Lua library that turns tree-sitter math trees into 2D character
art. Extracted from nabla.nvim: no Neovim dependency. Input is a math node
from any tree-sitter grammar plus a text accessor; output is a drawing of text lines and per-cell semantic kinds (number, symbol,
operator, parenthesis, variable) for colorizing.
]],
  license = "GPL-3.0-or-later",
}

dependencies = {
  "lua >= 5.1",
}

build = {
  type = "builtin",
  modules = {
    ["oplus"] = "lua/oplus.lua",
    ["oplus.ascii"] = "lua/oplus/ascii.lua",
    ["oplus.frontends"] = "lua/oplus/frontends.lua",
    ["oplus.grid"] = "lua/oplus/grid.lua",
    ["oplus.latex"] = "lua/oplus/latex.lua",
    ["oplus.latex_ts"] = "lua/oplus/latex_ts.lua",
    ["oplus.render"] = "lua/oplus/render.lua",
    ["oplus.symbols"] = "lua/oplus/symbols.lua",
    ["oplus.treesitter.lts"] = "lua/oplus/treesitter/lts.lua",
    ["oplus.typst"] = "lua/oplus/typst.lua",
    ["oplus.utf8"] = "lua/oplus/utf8.lua",
  },
}
