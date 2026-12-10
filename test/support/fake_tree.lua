-- Fake tree-sitter backend for specs.
--
-- Builds nodes that implement the Node contract (`type`, `named`,
-- `iter_children`, `child`, `field`) from nested `{ type, text | children }`
-- tables, and a `ctx` whose `text` slices the source by node byte range, like
-- Neovim's `vim.treesitter.get_node_text`.
--
--   local node, ctx = tree.build({ "math", { { "formula", "a + b" } } })

local M = {}

local Node = {}
Node.__index = Node

function Node:type() return self._type end
function Node:named() return self._named end

function Node:iter_children()
  local i = 0
  return function()
    i = i + 1
    return self._children[i]
  end
end

function Node:child(i)
  return self._children[i + 1]
end

function Node:field(name)
  return self._fields[name]
end

function Node:start_byte() return self._start end
function Node:end_byte() return self._stop end

local function flatten(spec)
  if type(spec) == "string" then return spec end
  local parts = {}
  for _, child in ipairs(spec[2] and { spec[2] } or {}) do
    parts[#parts + 1] = flatten(child)
  end
  return table.concat(parts)
end

local function build(spec, pos, fields)
  if type(spec) == "string" then
    local node = setmetatable({
      _type = "text", _named = false, _children = {}, _fields = {},
      _start = pos, _stop = pos + #spec,
    }, Node)
    return node, pos + #spec
  end
  local node = setmetatable({
    _type = spec[1], _named = true, _children = {}, _fields = fields or {},
    _start = pos,
  }, Node)
  local cur = pos
  for _, child in ipairs(spec[2] or {}) do
    local c
    c, cur = build(child, cur)
    node._children[#node._children + 1] = c
  end
  node._stop = cur
  return node, cur
end

--- Build a root node and its ctx from a nested spec.
function M.build(spec, fields)
  local root, stop = build(spec, 0, fields)
  local source = flatten(spec)
  assert(#source == stop, "spec source length mismatch: " .. #source .. " vs " .. stop)
  local ctx = {
    text = function(node) return source:sub(node:start_byte() + 1, node:end_byte()) end,
  }
  return root, ctx
end

return M
