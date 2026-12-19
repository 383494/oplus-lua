-- Minimal busted-compatible describe/it runner, so the suite runs with plain
-- Lua when busted is unavailable. When busted is present it is used instead.
--
--   lua test/run.lua [pattern]

local here = (debug.getinfo(1, "S").source:gsub("^@", "")):match("^(.*)/test/")
local root = os.getenv("OPLUS_ROOT") or here or "."
package.path = root .. "/lua/?.lua;" .. root .. "/?.lua;" .. package.path

local tests = {}
local prefix = {}

local function fail(msg, level)
  error(msg, (level or 1) + 1)
end

_G.describe = function(name, fn)
  table.insert(prefix, name)
  fn()
  table.remove(prefix)
end

_G.pending = function()
  tests[#tests + 1] = { name = table.concat(prefix, " ") .. " (pending)", pending = true }
end
_G.it = function(name, fn)
  tests[#tests + 1] = { name = table.concat(prefix, " ") .. " " .. name, fn = fn }
end

local function deep_equal(a, b)
  if type(a) ~= "table" or type(b) ~= "table" then return a == b end
  for k, v in pairs(a) do
    if not deep_equal(v, b[k]) then return false end
  end
  for k in pairs(b) do
    if a[k] == nil then return false end
  end
  return true
end

_G.assert = setmetatable({
  equal = function(expected, actual, msg)
    if not deep_equal(expected, actual) then
      fail(msg or ("expected " .. tostring(expected) .. ", got " .. tostring(actual)), 2)
    end
  end,
  same = function(expected, actual, msg)
    if not deep_equal(expected, actual) then
      fail(msg or ("expected " .. tostring(expected) .. ", got " .. tostring(actual)), 2)
    end
  end,
  truthy = function(v, msg)
    if not v then fail(msg or "expected truthy value", 2) end
  end,
  falsy = function(v, msg)
    if v then fail(msg or "expected falsy value", 2) end
  end,
  is_nil = function(v, msg)
    if v ~= nil then fail(msg or ("expected nil, got " .. tostring(v)), 2) end
  end,
  matches = function(pat, s, msg)
    if type(s) ~= "string" or not s:match(pat) then
      fail(msg or ("expected " .. tostring(s) .. " to match " .. pat), 2)
    end
  end,
  has_error = function(fn, pat, msg)
    local ok, err = pcall(fn)
    if ok then fail(msg or "expected an error", 2) end
    -- `pat` may be a Lua pattern or a literal message (busted's
    -- assert.has_error compares literally), so also try a plain substring.
    if pat and not (tostring(err):match(pat) or tostring(err):find(pat, 1, true)) then
      fail(msg or ("expected error matching " .. pat .. ", got " .. tostring(err)), 2)
    end
  end,
}, { __call = function(_, v, msg)
  if not v then fail(msg or "expected truthy value", 2) end
end })

local pattern = arg and arg[1]
for _, file in ipairs({
  "utf8_spec", "frontends_spec", "latex_spec", "typst_spec",
  "render_spec", "lts_spec", "symbols_spec", "typst_sym_spec",
}) do
  loadfile(root .. "/test/specs/" .. file .. ".lua")()
end

local passed, failed = 0, {}
for _, t in ipairs(tests) do
  if not t.pending and (not pattern or t.name:match(pattern)) then
    local ok, err = pcall(t.fn)
    if ok then
      passed = passed + 1
    else
      failed[#failed + 1] = { t.name, err }
    end
  end
end

for _, f in ipairs(failed) do
  io.stderr:write("FAIL: " .. f[1] .. "\n  " .. tostring(f[2]) .. "\n")
end
print(string.format("%d passed, %d failed", passed, #failed))
if #failed > 0 then os.exit(1) end
