-- Symbol coverage: every entry in the glyph tables of oplus.symbols must
-- survive the layout path, and both tree-sitter frontends must turn it into a
-- non-empty drawing. Tables are grouped into one `it` each; a failure names the
-- first offending symbol.
local oplus = require("oplus")
local ascii = require("oplus.ascii")
local symbols = require("oplus.symbols")
local ts = require("test.support.ts")

-- Deterministic iteration so the reported symbol is stable across runs.
local function sorted_keys(t)
  local keys = {}
  for k in pairs(t) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
  return keys
end

local function has_content(lines)
  for _, line in ipairs(lines or {}) do
    if line:match("%S") then return true end
  end
  return false
end

local function label(tname, key)
  return tname .. "[" .. tostring(key) .. "]"
end

-- Layout-only entry point: try each hand-built expression list until one
-- lays out with at least one row.
local function check_layout(tname, key, candidates)
  local last
  for _, exps in ipairs(candidates) do
    local ok, g = pcall(ascii.to_ascii, exps, 1)
    if not ok then
      last = tostring(g)
    elseif g and g.h >= 1 then
      return
    else
      last = "layout produced no rows"
    end
  end
  error(label(tname, key) .. ": " .. tostring(last), 0)
end

-- Command-style names go through the funexp dispatch (where the symbol tables
-- are consulted); some names are decorators and need an operand.
local function command_candidates(name)
  return {
    { { kind = "funexp", sym = name } },
    { { kind = "funexp", sym = name }, { kind = "symexp", sym = "x" } },
  }
end

local function attach_candidates(ch, marker)
  return {
    {
      { kind = "symexp", sym = "x" },
      { kind = marker },
      { kind = "explist", exps = { { kind = "symexp", sym = ch } } },
    },
    { { kind = "symexp", sym = ch } },
  }
end

local function font_candidates(tname, ch)
  return {
    {
      { kind = "funexp", sym = tname },
      { kind = "explist", exps = { { kind = "symexp", sym = ch } } },
    },
    { { kind = "symexp", sym = ch } },
  }
end

local function frac_candidates(a, b)
  return {
    {
      { kind = "symexp", sym = "x" },
      { kind = "supexp" },
      { kind = "explist", exps = {
        { kind = "funexp", sym = "frac", args = {
          { kind = "explist", exps = { { kind = "numexp", num = a } } },
          { kind = "explist", exps = { { kind = "numexp", num = b } } },
        } },
      } },
    },
  }
end

describe("symbols layout", function()
  for _, tname in ipairs({ "greek_etc", "special_nums", "special_syms", "plain_functions" }) do
    local table_name = tname
    it(table_name, function()
      for _, name in ipairs(sorted_keys(symbols[table_name])) do
        check_layout(table_name, name, command_candidates(name))
      end
    end)
  end

  it("sub_letters", function()
    for _, ch in ipairs(sorted_keys(symbols.sub_letters)) do
      check_layout("sub_letters", ch, attach_candidates(ch, "subexp"))
    end
  end)

  it("sup_letters", function()
    for _, ch in ipairs(sorted_keys(symbols.sup_letters)) do
      check_layout("sup_letters", ch, attach_candidates(ch, "supexp"))
    end
  end)

  for _, tname in ipairs({ "mathbb", "mathcal", "mathfrak" }) do
    local table_name = tname
    it(table_name, function()
      for _, ch in ipairs(sorted_keys(symbols[table_name])) do
        check_layout(table_name, ch, font_candidates(table_name, ch))
      end
    end)
  end

  it("frac_set", function()
    for _, a in ipairs(sorted_keys(symbols.frac_set)) do
      for _, b in ipairs(sorted_keys(symbols.frac_set[a])) do
        check_layout("frac_set", tostring(a) .. "/" .. tostring(b), frac_candidates(a, b))
      end
    end
  end)
end)

-- Tree-sitter entry points -------------------------------------------------

local function find(node, t)
  if node:type() == t then return node end
  for child in node:iter_children() do
    local found = find(child, t)
    if found then return found end
  end
end

-- Render `source`; returns true when it produced a drawing with visible
-- content, false plus the error otherwise.
local function render_ok(parser, lang, source, math_only)
  local ok, err = pcall(function()
    local tree = parser:parse(source)
    local node = tree:root_node()
    if math_only then
      node = find(node, "math")
      if not node then error("no math node", 0) end
    end
    local drawing = oplus.render(node, {
      lang = lang,
      text = function(n) return ts.text(n, tree:source_text()) end,
      strict = true,
    })
    if not has_content(drawing.lines) then error("empty drawing", 0) end
  end)
  return ok, err
end

local function check_render(tname, key, parser, lang, sources, math_only)
  local last
  for _, source in ipairs(sources) do
    local ok, err = render_ok(parser, lang, source, math_only)
    if ok then return end
    last = tostring(err) .. " in " .. source
  end
  error(label(tname, key) .. ": " .. tostring(last), 0)
end

local function latex_sources(name)
  return { "$\\" .. name .. "$", "$\\" .. name .. " x$" }
end

local function typst_sources(name)
  return { "$" .. name .. "$", "$" .. name .. "(x)$" }
end

local function latex_font_sources(tname, ch)
  return { "$\\" .. tname .. "{" .. ch .. "}$" }
end

local function typst_font_sources(tname, ch)
  return { "$" .. tname .. "(\"" .. ch .. "\")$" }
end

local function latex_attach_sources(ch, marker)
  if marker == "subexp" then return { "$x_{\\text{" .. ch .. "}}$" } end
  return { "$x^{\\text{" .. ch .. "}}$" }
end

local function typst_attach_sources(ch, marker)
  if marker == "subexp" then return { "$x_(\"" .. ch .. "\")$" } end
  return { "$x^(\"" .. ch .. "\")$" }
end

local function latex_frac_sources(a, b)
  return { "$\\frac{" .. a .. "}{" .. b .. "}$" }
end

local function typst_frac_sources(a, b)
  return { "$frac(" .. a .. ", " .. b .. ")$" }
end

local function symbol_specs(lang)
  local sources = lang == "latex" and latex_sources or typst_sources
  local specs = {}
  for _, tname in ipairs({ "greek_etc", "special_nums", "special_syms", "plain_functions" }) do
    specs[#specs + 1] = {
      tname,
      symbols[tname],
      function(name) return sources(name) end,
    }
  end
  local attach = lang == "latex" and latex_attach_sources or typst_attach_sources
  specs[#specs + 1] = { "sub_letters", symbols.sub_letters, function(ch) return attach(ch, "subexp") end }
  specs[#specs + 1] = { "sup_letters", symbols.sup_letters, function(ch) return attach(ch, "supexp") end }
  local font = lang == "latex" and latex_font_sources or typst_font_sources
  for _, tname in ipairs({ "mathbb", "mathcal", "mathfrak" }) do
    specs[#specs + 1] = {
      tname,
      symbols[tname],
      function(ch) return font(tname, ch) end,
    }
  end
  local frac = lang == "latex" and latex_frac_sources or typst_frac_sources
  specs[#specs + 1] = {
    "frac_set",
    symbols.frac_set,
    nil, -- nested table, handled below
  }
  return specs, frac
end

local function define_language_specs(lang, parser)
  describe("symbols " .. lang, function()
    if not parser then
      pending(lang .. " tree-sitter parser not available")
      return
    end
    local specs, frac = symbol_specs(lang)
    for _, spec in ipairs(specs) do
      local tname, entries, source_of = spec[1], spec[2], spec[3]
      it(tname, function()
        if tname == "frac_set" then
          for _, a in ipairs(sorted_keys(entries)) do
            for _, b in ipairs(sorted_keys(entries[a])) do
              check_render(tname, tostring(a) .. "/" .. tostring(b), parser, lang, frac(a, b), lang == "typst")
            end
          end
        else
          for _, key in ipairs(sorted_keys(entries)) do
            check_render(tname, key, parser, lang, source_of(key), lang == "typst")
          end
        end
      end)
    end
  end)
end

define_language_specs("latex", ts.parser("latex"))
define_language_specs("typst", ts.parser("typst"))
