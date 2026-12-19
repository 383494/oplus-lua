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

-- IR-level specs through the Typst frontend with hand-built nodes, so they run
-- without a tree-sitter parser.
local fake = require("test.support.fake_tree")

local function ir_of(spec)
  local node, ctx = fake.build(spec)
  local parsed = oplus.parse_math_node(node, "typst", ctx.text)
  assert.same({ kind = "explist" }, { kind = parsed.kind })
  return parsed.exps
end

describe("oplus.typst mappings", function()
  it("renders standalone delimiter variants as plain glyphs", function()
    assert.same({ kind = "symexp", sym = "⟅" },
      ir_of({ "math", { { "formula", { { "ident", { "bag" } } } } } })[1])
    assert.same({ kind = "symexp", sym = "[" },
      ir_of({ "math", { { "formula", { { "field", { { "ident", { "bracket" } }, ".", { "ident", { "l" } } } } } } } })[1])
    assert.same({ kind = "symexp", sym = "⟫" },
      ir_of({ "math", { { "formula", { { "field", {
        { "field", { { "ident", { "chevron" } }, ".", { "ident", { "r" } } } },
        ".", { "ident", { "double" } },
      } } } } } })[1])
    assert.same({ kind = "symexp", sym = "⏞" },
      ir_of({ "math", { { "formula", { { "field", { { "ident", { "brace" } }, ".", { "ident", { "t" } } } } } } } })[1])
  end)

  it("maps symbolic names to oplus names", function()
    assert.same({ kind = "funexp", sym = "wedge" },
      ir_of({ "math", { { "formula", { { "ident", { "and" } } } } } })[1])
    assert.same({ kind = "funexp", sym = "Rightarrow" },
      ir_of({ "math", { { "formula", { { "field", { { "ident", { "arrow" } }, ".", { "ident", { "r" } }, ".", { "ident", { "double" } } } } } } } })[1])
  end)

  it("keeps accent behavior in call position", function()
    local exps = ir_of({ "math", { { "formula", { { "call", {
      { "ident", { "dot" } },
      { "formula", { { "letter", { "x" } } } },
    } } } } } })
    assert.same({ kind = "funexp", sym = "dot" }, exps[1])
    assert.same({ kind = "symexp", sym = "x" }, exps[2].exps[1])
  end)
end)
