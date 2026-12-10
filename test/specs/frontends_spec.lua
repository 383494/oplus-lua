require("oplus")
local frontends = require("oplus.frontends")

describe("oplus.frontends", function()
  it("lists built-in languages equally", function()
    local langs = {}
    for _, l in ipairs(frontends.langs()) do langs[l] = true end
    assert.truthy(langs.latex)
    assert.truthy(langs.typst)
  end)

  it("registers and replaces frontends by name", function()
    local fake = { parse_math_node = function() return { kind = "explist", exps = {} } end }
    frontends.register("spec-lang", fake)
    assert.same(fake, frontends.get("spec-lang"))
    local other = { parse_math_node = fake.parse_math_node }
    frontends.register("spec-lang", other)
    assert.same(other, frontends.get("spec-lang"))
  end)

  it("rejects malformed frontends", function()
    assert.has_error(function() frontends.register("bad", {}) end, "oplus: frontend must implement parse_math_node(node, ctx)")
  end)
end)
