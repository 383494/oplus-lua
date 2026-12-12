-- tree-sitter Typst fixtures. Inputs are wrapped in `$...$`; the math node is
-- the `math` child of the document root.
local oplus = require("oplus")
local fixture = require("test.support.fixture")
local ts = require("test.support.ts")

local here = (debug.getinfo(1, "S").source:gsub("^@", "")):match("^(.*)/test/")
local root = os.getenv("OPLUS_ROOT") or here or "."
local parser = ts.parser("typst")

local function find(node, t)
  if node:type() == t then return node end
  for child in node:iter_children() do
    local found = find(child, t)
    if found then return found end
  end
end

describe("oplus.typst", function()
  if not parser then
    pending("typst tree-sitter parser not available")
    return
  end
  for _, path in ipairs(fixture.paths(root .. "/test/fixtures/typst")) do
    local name = path:match("([^/]+)%.txt$")
    it(name, function()
      local input, expected = fixture.read(path)
      local tree = parser:parse("$" .. input .. "$")
      if not tree then pending("typst tree-sitter parser not available"); return end
      local math = find(tree:root_node(), "math")
      assert.truthy(math, "no math node for " .. name)
      local drawing = oplus.render(math, {
        lang = "typst",
        text = function(node) return ts.text(node, tree:source_text()) end,
      })
      assert.same(expected, drawing.lines, name)
    end)
  end
end)
