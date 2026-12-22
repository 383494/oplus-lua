local oplus = require("oplus")
local frontends = require("oplus.frontends")
local symbols = require("oplus.symbols")
local fake = require("test.support.fake_tree")

-- A fake math node whose source text is `text`. The leading empty child keeps
-- the built node spans aligned with the source (see spec/fake_tree.lua).
local function node(text, t)
  return fake.build({ t or "math", { { "pad" }, text } })
end

local char_pattern = "[%z\1-\127\194-\244][\128-\191]*"

-- Every non-space character drawn on a line is stored in `cells` at its
-- column with the same content.
local function assert_cells_match(d)
  for y, line in ipairs(d.lines) do
    local x = 0
    for ch in line:gmatch(char_pattern) do
      x = x + 1
      if ch ~= " " then
        local cell = d.cells[y] and d.cells[y][x]
        assert.truthy(cell, "missing cell at " .. y .. "," .. x)
        assert.same(ch, cell.content)
      end
    end
  end
end

local function register_sym(lang)
  frontends.register(lang, {
    parse_math_node = function()
      return { kind = "explist", exps = { { kind = "symexp", sym = "a" } } }
    end,
  })
end

local function register_frac(lang)
  frontends.register(lang, {
    parse_math_node = function()
      return { kind = "explist", exps = {
        { kind = "funexp", sym = "frac" },
        { kind = "symexp", sym = "a" },
        { kind = "symexp", sym = "b" },
      } }
    end,
  })
end

describe("oplus.render", function()
  it("requires opts.text", function()
    local n = node("a")
    assert.has_error(function()
      oplus.render(n, { lang = "latex" })
    end, "oplus: opts.text is required")
  end)

  it("rejects an unregistered lang", function()
    local n, ctx = node("a")
    assert.has_error(function()
      oplus.render(n, { lang = "spec-render-missing", text = ctx.text })
    end, "oplus: unsupported lang: spec-render-missing")
  end)

  it("renders through a registered frontend", function()
    register_sym("spec-render-sym")
    local n, ctx = node("a")
    local d = oplus.render(n, { lang = "spec-render-sym", text = ctx.text })
    assert.same({ "a" }, d.lines)
  end)

  it("passes node text to the frontend through ctx.text", function()
    frontends.register("spec-render-num", {
      parse_math_node = function(n, ctx)
        return { kind = "numexp", num = tonumber(ctx.text(n)) }
      end,
    })
    local n, ctx = node("7")
    local d = oplus.render(n, { lang = "spec-render-num", text = ctx.text })
    assert.same({ "7" }, d.lines)
    assert.same("num", d.cells[1][1].t)
  end)

  it("returns the raw source text on frontend errors unless strict", function()
    frontends.register("spec-render-error", {
      parse_math_node = function() error("boom from frontend") end,
    })
    local n, ctx = node("a + b")
    local d = oplus.render(n, { lang = "spec-render-error", text = ctx.text })
    assert.same({ "a + b" }, d.lines)
    assert.same("sym", d.cells[1][1].t)
    assert.has_error(function()
      oplus.render(n, { lang = "spec-render-error", text = ctx.text, strict = true })
    end, "boom from frontend")
  end)

  it("renders the raw source text when layout fails", function()
    frontends.register("spec-render-bad-ir", {
      parse_math_node = function()
        return { kind = "explist", exps = { { kind = "weird" } } }
      end,
    })
    local n, ctx = node("foo bar")
    local d = oplus.render(n, { lang = "spec-render-bad-ir", text = ctx.text })
    assert.same({ "foo bar" }, d.lines)
    assert.has_error(function()
      oplus.render(n, { lang = "spec-render-bad-ir", text = ctx.text, strict = true })
    end, "Unrecognized token")
  end)

  it("applies style overrides only for the call", function()
    register_frac("spec-render-frac")
    local n, ctx = node("a")
    local plain = oplus.render(n, { lang = "spec-render-frac", text = ctx.text })
    assert.same("―", plain.lines[2])

    local styled = oplus.render(n, {
      lang = "spec-render-frac",
      text = ctx.text,
      style = { div_middle_bar = "=" },
    })
    assert.same("=", styled.lines[2])
    assert.same("―", symbols.style.div_middle_bar)
  end)

  it("exposes drawing metadata", function()
    register_sym("spec-render-meta")
    local n, ctx = node("a")
    local simple = oplus.render(n, { lang = "spec-render-meta", text = ctx.text })
    assert.same(1, simple.my)
    assert.same("a", simple.lines[1])
    assert.same("a", tostring(simple))
    assert_cells_match(simple)

    register_frac("spec-render-meta-frac")
    local frac = oplus.render(n, { lang = "spec-render-meta-frac", text = ctx.text })
    assert.same(2, frac.my)
    assert.same(table.concat(frac.lines, "\n"), tostring(frac))
    assert_cells_match(frac)
  end)

  it("prefixes unknown funexp names only when the frontend asks for it", function()
    local function register_unknown(lang, prefix)
      frontends.register(lang, {
        unknown_prefix = prefix,
        parse_math_node = function()
          return { kind = "explist", exps = { { kind = "funexp", sym = "foo" } } }
        end,
      })
    end
    local n, ctx = node("a")

    register_unknown("spec-render-neutral")
    assert.same({ "foo" },
      oplus.render(n, { lang = "spec-render-neutral", text = ctx.text }).lines)

    register_unknown("spec-render-prefixed", "\\")
    assert.same({ "\\foo" },
      oplus.render(n, { lang = "spec-render-prefixed", text = ctx.text }).lines)

    -- The prefix is scoped to the call and restored afterwards.
    assert.same({ "foo" },
      oplus.render(n, { lang = "spec-render-neutral", text = ctx.text }).lines)
    assert.same("", oplus.ascii.get_unknown_prefix())
  end)
end)
