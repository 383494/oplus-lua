-- Typst symbol oracle: typst's `sym` namespace names every glyph it ships.
-- The fixtures hold the typst 0.15.1 contents as `name<TAB>glyph`, once for
-- the top-level names (their default glyph) and once for every dotted
-- variant. A name oplus maps must draw exactly typst's glyph; a name that
-- stays literal is unmapped (skipped), and an operator or accent that needs
-- an operand draws nothing on its own (also skipped).
local oplus = require("oplus")
local ts = require("test.support.ts")

local here = (debug.getinfo(1, "S").source:gsub("^@", "")):match("^(.*)/test/")
local root = os.getenv("OPLUS_ROOT") or here or "."
local parser = ts.parser("typst")
local fixture = root .. "/test/fixtures/typst_sym"

local function find(node, t)
  if node:type() == t then return node end
  for child in node:iter_children() do
    local found = find(child, t)
    if found then return found end
  end
end

-- The typst dump is source text: `\\` is one backslash and `\u{...}` is a
-- code point. Variation selectors only request text/emoji presentation,
-- which oplus never draws.
local function codepoint(cp)
  if cp < 0x80 then return string.char(cp) end
  if cp < 0x800 then
    return string.char(0xC0 + math.floor(cp / 0x40), 0x80 + cp % 0x40)
  end
  if cp < 0x10000 then
    return string.char(0xE0 + math.floor(cp / 0x1000),
      0x80 + math.floor(cp / 0x40) % 0x40, 0x80 + cp % 0x40)
  end
  return string.char(0xF0 + math.floor(cp / 0x40000),
    0x80 + math.floor(cp / 0x4000) % 0x40,
    0x80 + math.floor(cp / 0x40) % 0x40, 0x80 + cp % 0x40)
end

local function normalize(s)
  s = s:gsub("\\u{([0-9a-fA-F]+)}", function(hex)
    return codepoint(tonumber(hex, 16))
  end)
  s = s:gsub("\\\\", "\\")
  s = s:gsub("\239\184\128", "") -- U+FE00 variation selector 1
  s = s:gsub("\239\184\142", "") -- U+FE0E text presentation
  s = s:gsub("\239\184\143", "") -- U+FE0F emoji presentation
  return s:match("^%s*(.-)%s*$")
end

-- Accepted differences between typst's glyph and oplus's drawing. Each entry
-- must stay renderable (checked below), so the list cannot go stale silently.
local exceptions = {
  -- typst keeps a combining accent where oplus draws a standalone glyph.
  ["dot.double"] = true, -- typst combining diaeresis vs oplus ‥
  ["dot.triple"] = true, -- typst combining triple dot above vs oplus …
  ["dot.quad"] = true, -- typst combining quadruple dot above vs oplus ⃜
  -- typst appends a variation selector to the plain glyph.
  ["emptyset.zero"] = true, -- typst ∅ plus VS1 vs oplus ∅
  ["nothing.zero"] = true, -- typst ∅ plus VS1 vs oplus ∅
  ["inter.sq.serif"] = true, -- typst ⊓ plus VS1 vs oplus ⊓
  ["union.sq.serif"] = true, -- typst ⊔ plus VS1 vs oplus ⊔
  -- oplus reads these names differently from typst's default glyph.
  ["circle"] = true, -- oplus draws circle as an accent ∘, typst's default is the stroked ○
  ["note"] = true, -- oplus maps note to the quarter note ♩, typst's default is note.up 🎜
}

-- Render `$key$`; nil when the parser produced no math node.
local function render_key(key)
  local source = "$" .. key .. "$"
  local tree = parser:parse(source)
  if not tree then return nil end
  local math_node = find(tree:root_node(), "math")
  if not math_node then return nil end
  local drawing = oplus.render(math_node, {
    lang = "typst",
    text = function(node) return ts.text(node, tree:source_text()) end,
  })
  return drawing.lines or {}
end

local function oracle(path)
  local entries = {}
  for line in io.lines(path) do
    local name, glyph = line:match("^([^\t]+)\t(.*)$")
    assert.truthy(name, "malformed oracle line in " .. path .. ": " .. line)
    entries[#entries + 1] = { name = name, glyph = glyph }
  end
  return entries
end

local function check_oracle(path)
  local failures, checked = {}, 0
  for _, entry in ipairs(oracle(path)) do
    local expected = normalize(entry.glyph)
    -- An empty glyph is a module (e.g. `control`), not a symbol.
    if expected ~= "" then
      local lines = render_key(entry.name)
      if not lines then
        pending("typst tree-sitter parser not available")
        return
      end
      local actual = normalize(table.concat(lines, "\n"))
      -- Unmapped names stay literal, and operators/accents need an operand
      -- and draw nothing on their own.
      if actual ~= "" and not actual:find(entry.name, 1, true) then
        checked = checked + 1
        if (#lines ~= 1 or actual ~= expected) and not exceptions[entry.name] then
          failures[#failures + 1] = string.format("%s typst=%s oplus=%s",
            entry.name, expected, actual)
        end
      end
    end
  end
  assert.truthy(checked > 0, "no oracle entry was checked")
  if #failures > 0 then
    error(#failures .. " glyph mismatch(es):\n  " .. table.concat(failures, "\n  "), 0)
  end
end

local function exception_names()
  local names = {}
  for name in pairs(exceptions) do names[#names + 1] = name end
  table.sort(names)
  return names
end

describe("typst_sym oracle", function()
  if not parser then
    pending("typst tree-sitter parser not available")
    return
  end

  it("top-level names", function()
    check_oracle(fixture .. "/names.txt")
  end)

  it("dotted variants", function()
    check_oracle(fixture .. "/variants.txt")
  end)

  it("keeps the explained exceptions renderable", function()
    for _, name in ipairs(exception_names()) do
      local lines = render_key(name)
      assert.truthy(lines and #lines > 0 and normalize(table.concat(lines, "\n")) ~= "",
        name .. " no longer renders; drop it from the exceptions list")
    end
  end)

  it("renders mod, dots and mod under a sum", function()
    assert.same({ "a mod b" }, render_key("a mod b"))
    assert.same({ " ⋯ " }, render_key("dots"))
    assert.same({
      "   n          ",
      "   ∑     mod p",
      "(i = 0)       ",
    }, render_key("sum_(i=0)^n mod p"))
  end)
end)
