-- Spec for the lua-tree-sitter adapter, driven by plain Lua tables that mimic
-- the raw node surface (type/child_count/child/start_byte/end_byte...).
local lts = require("oplus.treesitter.lts")
local frontends = require("oplus.frontends")
local oplus = require("oplus")

-- Build a raw node.
--   opts.fields     maps field name -> child index (0-based) for child_by_field_name
--   opts.field_ids  maps field id -> child index for child_by_field_id
--   opts.by_name    expose child_by_field_name
--   opts.by_id      expose child_by_field_id
--   opts.is_named   expose is_named returning this value
--   opts.named_method expose named returning this value
local function raw_node(t, start_byte, end_byte, children, opts)
  opts = opts or {}
  children = children or {}
  local node = {
    _type = t,
    _start = start_byte,
    _end = end_byte,
    _children = children,
    _fields = opts.fields or {},
    _field_ids = opts.field_ids or {},
  }

  function node:type() return self._type end
  function node:child_count() return #self._children end
  function node:child(i) return self._children[i + 1] end
  function node:start_byte() return self._start end
  function node:end_byte() return self._end end
  if opts.is_named ~= nil then
    function node:is_named() return opts.is_named end
  end
  if opts.named_method ~= nil then
    function node:named() return opts.named_method end
  end
  -- The adapter invokes field accessors without `self` (`n.child_by_field_name(name)`),
  -- so the fakes are plain functions closing over the node.
  if opts.by_name then
    node.child_by_field_name = function(name)
      local i = node._fields[name]
      return i and children[i + 1] or nil
    end
  end
  if opts.by_id then
    node.child_by_field_id = function(id)
      local i = node._field_ids[id]
      return i and children[i + 1] or nil
    end
  end
  return node
end

describe("oplus.treesitter.lts", function()
  it("slices source by 0-based byte range (exclusive end)", function()
    local ctx = lts.new("abcde")
    local node = raw_node("id", 1, 3)
    assert.same("bc", ctx.text(node))
  end)

  it("forwards type and wraps children in order, 0-based", function()
    local first = raw_node("num", 0, 1)
    local second = raw_node("op", 1, 2)
    local root = raw_node("math", 0, 2, { first, second })
    local ctx = lts.new("1+")
    local wrapped = lts.wrap(root, ctx)

    assert.same("math", wrapped:type())

    local types = {}
    for child in wrapped:iter_children() do
      types[#types + 1] = child:type()
    end
    assert.same({ "num", "op" }, types)

    assert.same("num", wrapped:child(0):type())
    assert.same("op", wrapped:child(1):type())
    assert.is_nil(wrapped:child(2))
  end)

  it("defaults named to true when the raw node has no accessor", function()
    local wrapped = lts.wrap(raw_node("math", 0, 0), lts.new(""))
    assert.same(true, wrapped:named())
  end)

  it("prefers is_named over named", function()
    local only_named = lts.wrap(
      raw_node("a", 0, 0, {}, { named_method = false }),
      lts.new("")
    )
    assert.same(false, only_named:named())

    local both = lts.wrap(
      raw_node("b", 0, 0, {}, { is_named = false, named_method = true }),
      lts.new("")
    )
    assert.same(false, both:named())
  end)

  it("caches wrappers per raw node", function()
    local ctx = lts.new("")
    local raw = raw_node("math", 0, 0)
    local a = lts.wrap(raw, ctx)
    local b = lts.wrap(raw, ctx)
    assert.truthy(a == b, "expected the same wrapper table")
  end)

  it("resolves fields by name", function()
    local target = raw_node("id", 0, 1)
    local other = raw_node("op", 1, 2)
    local wrapped = lts.wrap(
      raw_node("math", 0, 2, { target, other }, { fields = { lhs = 0 }, by_name = true }),
      lts.new("1+")
    )
    assert.same("id", wrapped:field("lhs"):type())
    assert.is_nil(wrapped:field("missing"))
  end)

  it("falls back to the language field id and child_by_field_id", function()
    local target = raw_node("id", 0, 1)
    local other = raw_node("op", 1, 2)
    local lang = {
      field_id_for_name = function(_, name)
        if name == "rhs" then return 7 end
      end,
    }
    local wrapped = lts.wrap(
      raw_node("math", 0, 2, { target, other }, { field_ids = { [7] = 1 }, by_id = true }),
      lts.new("1+", lang)
    )
    assert.same("op", wrapped:field("rhs"):type())
    assert.is_nil(wrapped:field("unknown"))
  end)

  it("prefers child_by_field_name over the language lookup", function()
    local by_name_child = raw_node("id", 0, 1)
    local by_id_child = raw_node("op", 1, 2)
    local lang = { field_id_for_name = function() return 7 end }
    local wrapped = lts.wrap(
      raw_node("math", 0, 2, { by_name_child, by_id_child }, {
        fields = { term = 0 },
        field_ids = { [7] = 1 },
        by_name = true,
        by_id = true,
      }),
      lts.new("1+", lang)
    )
    assert.same("id", wrapped:field("term"):type())
  end)

  it("returns nil for a field when no resolver is present", function()
    local wrapped = lts.wrap(raw_node("math", 0, 1), lts.new("1"))
    assert.is_nil(wrapped:field("anything"))
  end)

  it("builds a context and wrapped root from M.context", function()
    local root = raw_node("math", 0, 5)
    local ctx, wrapped = lts.context(root, "12345")
    assert.same("math", wrapped:type())
    assert.same("12345", ctx.text(wrapped))
  end)

  it("renders a nested tree end-to-end", function()
    local formula = raw_node("formula", 0, 7)
    local root = raw_node("math", 0, 7, { formula })
    local ctx, wrapped = lts.context(root, "formula")

    frontends.register("lts-spec", {
      parse_math_node = function(node, c)
        return {
          kind = "explist",
          exps = { { kind = "symexp", sym = c.text(node) } },
        }
      end,
    })

    local drawing = oplus.render(wrapped, { lang = "lts-spec", text = ctx.text })
    assert.same({ "formula" }, drawing.lines)
  end)
end)
