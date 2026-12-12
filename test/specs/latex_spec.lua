-- tree-sitter LaTeX fixtures. Inputs are wrapped in `$...$` as the plugin
-- does; the expected drawing comes from the fixture's output section.
local oplus = require("oplus")
local fixture = require("test.support.fixture")
local ts = require("test.support.ts")

local here = (debug.getinfo(1, "S").source:gsub("^@", "")):match("^(.*)/test/")
local root = os.getenv("OPLUS_ROOT") or here or "."
local parser = ts.parser("latex")

describe("oplus.latex", function()
  if not parser then
    pending("latex tree-sitter parser not available")
    return
  end
  for _, path in ipairs(fixture.paths(root .. "/test/fixtures/latex")) do
    local name = path:match("([^/]+)%.txt$")
    it(name, function()
      local input, expected = fixture.read(path)
      local tree = parser:parse("$" .. input .. "$")
      if not tree then pending("latex tree-sitter parser not available"); return end
      local drawing = oplus.render(tree:root_node(), {
        lang = "latex",
        text = function(node) return ts.text(node, tree:source_text()) end,
      })
      assert.same(expected, drawing.lines, name)
    end)
  end
end)
