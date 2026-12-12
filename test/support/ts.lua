-- Tree-sitter parser access for specs.
--
-- In order of preference:
--  1. Neovim's tree-sitter (`nvim -l test/run.lua`): nodes already satisfy the
--     Node contract and the grammar ships with the editor.
--  2. lua-tree-sitter (`require("tree-sitter")`, grammars via TS_LANG_PATH).
-- Returns nil when neither is available; specs then mark themselves pending.

local M = {}

local function nvim_tree(lang)
  if not (_G.vim and vim.treesitter and vim.treesitter.get_string_parser) then
    return nil
  end
  local Trees = {}
  Trees.__index = Trees
  function Trees:root_node() return self.root end
  function Trees:source_text() return self.source end
  return {
    parse = function(_, source)
      local ok, parser = pcall(vim.treesitter.get_string_parser, source, lang)
      if not ok or not parser then return nil end
      local ok2, trees = pcall(function() return parser:parse() end)
      if not ok2 or not trees or not trees[1] then return nil end
      return setmetatable({
        source = source,
        root = trees[1]:root(),
      }, Trees)
    end,
  }
end

local function lts_parser(lang)
  local ok, ts = pcall(require, "tree-sitter")
  if not ok then return nil end
  local lang_obj
  local dir = os.getenv("TS_LANG_PATH")
  if dir then
    lang_obj = ts.language.add(dir .. "/" .. lang .. ".so")
  else
    local ok2, l = pcall(ts.language.add, lang)
    if not ok2 then return nil end
    lang_obj = l
  end
  local parser = ts.new({ lang = lang_obj })
  return {
    parse = function(_, source)
      parser:set_source(source)
      return parser:parse()[1]
    end,
  }
end

--- Parser handle for `lang`, or nil.
function M.parser(lang)
  return nvim_tree(lang) or lts_parser(lang)
end

--- Node text accessor matching the parser host.
function M.text(node, source)
  if _G.vim and vim.treesitter and vim.treesitter.get_node_text then
    return vim.treesitter.get_node_text(node, source)
  end
  return source:sub(node:start_byte() + 1, node:end_byte())
end

return M
