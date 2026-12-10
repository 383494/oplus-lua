-- Frontend registry.
--
-- A frontend turns a tree-sitter math node into an expression list
-- (`{ kind = "explist", exps = { ... } }`), which `oplus.ascii` lays out.
-- Every language is registered the same way and handled the same way; adding
-- a language means implementing `parse_math_node(node, ctx)` and registering
-- it, nothing else:
--
--   require("oplus.frontends").register("mylang", {
--     parse_math_node = function(node, ctx) ... end,
--   })
--
-- `ctx` carries `text(node) -> string` and may carry extra backend state.

local M = {}

local registry = {}

--- Register (or replace) the frontend for `lang`.
function M.register(lang, frontend)
  assert(type(lang) == "string" and lang ~= "", "oplus: lang must be a non-empty string")
  assert(
    type(frontend) == "table" and type(frontend.parse_math_node) == "function",
    "oplus: frontend must implement parse_math_node(node, ctx)"
  )
  registry[lang] = frontend
end

--- Frontend for `lang`, or nil.
function M.get(lang)
  return registry[lang]
end

--- Sorted list of registered languages.
function M.langs()
  local out = {}
  for lang in pairs(registry) do
    out[#out + 1] = lang
  end
  table.sort(out)
  return out
end

return M
