local frontends = require("oplus.frontends")
local ascii = require("oplus.ascii")
local grid = require("oplus.grid")
local symbols = require("oplus.symbols")
local utf8 = require("oplus.utf8")

local M = {}

local char_pattern = "[%z\1-\127\194-\244][\128-\191]*"

local Drawing = {}
Drawing.__index = Drawing

function Drawing:__tostring()
  return table.concat(self.lines, "\n")
end

-- Paint semantic kinds from the grid tree. Children are painted after their
-- parent, so the innermost grid owning a cell wins. Offsets are absolute:
-- `{ child, x, y }` entries shift by x columns and y rows.
local function paint(g, x0, y0, cells)
  if g.t then
    for y = 1, g.h do
      local row = cells[y0 + y]
      if not row then
        row = {}
        cells[y0 + y] = row
      end
      for x = 1, g.w do
        local cell = row[x0 + x]
        if not cell then
          cell = {}
          row[x0 + x] = cell
        end
        cell.t = g.t
      end
    end
  end
  for _, child in ipairs(g.children) do
    paint(child[1], x0 + child[2], y0 + child[3], cells)
  end
end

local function build_cells(g)
  local cells = {}
  paint(g, 0, 0, cells)
  for y, line in ipairs(g.content) do
    local row = cells[y]
    if not row then
      row = {}
      cells[y] = row
    end
    local x = 0
    for ch in line:gmatch(char_pattern) do
      x = x + 1
      if ch ~= " " or row[x] then
        local cell = row[x]
        if not cell then
          cell = {}
          row[x] = cell
        end
        cell.content = ch
      end
    end
  end
  return cells
end

local function new_drawing(g)
  return setmetatable({
    w = g.w,
    h = g.h,
    lines = g.content,
    cells = build_cells(g),
    my = g.my + 1, -- 1-based baseline row
    grid = g,
  }, Drawing)
end

local EMPTY_EXPLIST = { kind = "explist", exps = {} }

-- Raw source text of `node`, used as the fallback drawing when a frontend or
-- the layout raises and `strict` is not set. Returns an empty grid when the
-- node has no text.
local function raw_grid(node, ctx)
  local ok, text = pcall(ctx.text, node)
  if not ok or type(text) ~= "string" then text = "" end
  text = text:gsub("^%$", ""):gsub("%$$", ""):gsub("\n", " ")
  if text == "" then return ascii.to_ascii({ EMPTY_EXPLIST }, 1) end
  return grid:new(utf8.utfindex(text), 1, { text }, "sym")
end

-- Apply per-call style overrides to the shared `oplus.symbols.style` table and
-- restore it afterwards, even on error. Layout modules hold a reference to
-- that table, so in-place field updates reach them.
local function with_style(style, fn)
  if not style then return fn() end
  local saved = {}
  for k, v in pairs(style) do
    saved[k] = symbols.style[k]
    symbols.style[k] = v
  end
  local ok, res = pcall(fn)
  for k in pairs(style) do
    symbols.style[k] = saved[k]
  end
  if not ok then error(res, 0) end
  return res
end

-- Apply the frontend's `unknown_prefix` for the duration of the layout call
-- and restore the previous value afterwards, even on error.
local function with_unknown_prefix(frontend, fn)
  local saved = ascii.get_unknown_prefix()
  ascii.set_unknown_prefix(frontend.unknown_prefix or "")
  local ok, res = pcall(fn)
  ascii.set_unknown_prefix(saved)
  if not ok then error(res, 0) end
  return res
end

local function check_ctx(text)
  if type(text) ~= "function" then
    error("oplus: opts.text is required", 0)
  end
  return { text = text }
end

--- Parse `node` with the `lang` frontend. Returns the expression list.
function M.parse_math_node(node, lang, text)
  local frontend = frontends.get(lang)
  if not frontend then
    error("oplus: unsupported lang: " .. tostring(lang), 0)
  end
  return frontend.parse_math_node(node, check_ctx(text))
end

--- Render `node` to a drawing.
---
--- opts:
---   lang   (required) registered frontend name
---   text   (required) function(node) -> source text
---   style  optional overrides for `oplus.symbols.style`
---   strict optional; raise on unsupported constructs instead of rendering
---          the raw source text
function M.render(node, opts)
  opts = opts or {}
  local ctx = check_ctx(opts.text)
  local frontend = frontends.get(opts.lang)
  if not frontend then
    error("oplus: unsupported lang: " .. tostring(opts.lang), 0)
  end

  return with_style(opts.style, function()
    return with_unknown_prefix(frontend, function()
      local ok, g = pcall(function()
        local exp = frontend.parse_math_node(node, ctx)
        return ascii.to_ascii({ exp }, 1)
      end)
      if not ok then
        if opts.strict then error(g, 0) end
        return new_drawing(raw_grid(node, ctx))
      end
      return new_drawing(g)
    end)
  end)
end

return M
