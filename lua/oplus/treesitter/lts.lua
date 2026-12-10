-- Adapter for lua-tree-sitter (https://github.com/tree-sitter-grammars/lua-tree-sitter).
--
-- lua-tree-sitter nodes lack `iter_children`, `named` and `field(name)` on the
-- Node contract, so this module wraps them:
--
--   local ts = require("tree-sitter")
--   local parser = ts.new({ lang = ts.language.add("build/typst.so") })
--   parser:set_source(source)
--   local tree = parser:parse()[1]
--
--   local lts = require("oplus.treesitter.lts")
--   local ctx, root = lts.context(tree:root_node(), source, lang)
--   local drawing = require("oplus").render(root, { lang = "typst", text = ctx.text })
--
-- `lang` is optional; it is only needed for `field(name)` lookups.

local M = {}

local Node = {}
Node.__index = Node

local function raw(node)
  return node.raw or node
end

function Node:type()
  return self.raw:type()
end

function Node:named()
  local n = self.raw
  if n.is_named then return n:is_named() end
  if n.named then return n:named() end
  return true
end

function Node:iter_children()
  local n = self.raw
  local i, count = 0, n:child_count()
  return function()
    while i < count do
      local child = n:child(i)
      i = i + 1
      if child then
        return M.wrap(child, self.ctx)
      end
    end
    return nil
  end
end

-- 0-based, matching the Node contract (Neovim's convention).
function Node:child(i)
  local child = self.raw:child(i)
  return child and M.wrap(child, self.ctx) or nil
end

function Node:field(name)
  local n = self.raw
  local child
  if n.child_by_field_name then
    child = n.child_by_field_name(name)
  end
  if not child and self.ctx.lang and self.ctx.lang.field_id_for_name then
    local id = self.ctx.lang:field_id_for_name(name)
    if id ~= nil and n.child_by_field_id then
      child = n.child_by_field_id(id)
    end
  end
  return child and M.wrap(child, self.ctx) or nil
end

--- Wrap a lua-tree-sitter node for the Node contract (cached per ctx).
function M.wrap(node, ctx)
  local cached = ctx.nodes[raw(node)]
  if cached then return cached end
  local wrapped = setmetatable({ raw = raw(node), ctx = ctx }, Node)
  ctx.nodes[raw(node)] = wrapped
  return wrapped
end

--- Build a context for `source` (the full parsed text). `lang` is optional.
function M.new(source, lang)
  local ctx = {
    source = source,
    lang = lang,
    nodes = setmetatable({}, { __mode = "k" }),
  }
  ctx.text = function(node)
    local n = raw(node)
    return source:sub(n:start_byte() + 1, n:end_byte())
  end
  return ctx
end

--- Convenience: context plus wrapped root node.
function M.context(root, source, lang)
  local ctx = M.new(source, lang)
  return ctx, M.wrap(root, ctx)
end

return M
