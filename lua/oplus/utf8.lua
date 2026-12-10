-- Pure-Lua UTF-8 helpers, matching Neovim's `vim.str_utfindex` /
-- `vim.str_byteindex` for valid input (see src/nvim/mbyte.c: utf_ptr2len).
--
-- * `byteindex(s, i)`: 0-based byte index of the `i`-th (0-based) code point
--   start, or the continuation-byte position `i` falls on. `i` past the end
--   clamps to `#s`; `i` on a continuation byte clamps forward to the next
--   boundary. Negative `i` is invalid (nil).
-- * `utfindex(s, idx)`: code point count of `s`, or of `s:sub(1, idx)`.
--
-- Malformed bytes are counted one byte at a time (Neovim's utf_ptr2len
-- returns 1 for invalid, truncated, overlong, surrogate and out-of-range
-- sequences), so both directions round-trip on arbitrary byte strings.

local M = {}

local floor = math.floor
local band = function(a, b)
  -- Lua 5.1-safe bitwise and for bytes.
  local res, bit = 0, 1
  while a > 0 and b > 0 do
    if a % 2 == 1 and b % 2 == 1 then res = res + bit end
    a, b, bit = floor(a / 2), floor(b / 2), bit * 2
  end
  return res
end

-- Byte length of the code point starting at byte `p` (1-based), as Neovim's
-- utf_ptr2len: 0 at end of string; 1 for ASCII, invalid lead bytes, and
-- overlong/surrogate/out-of-range sequences; otherwise 2-4.
local function charlen(s, p, n)
  if p > n then return 0 end
  local c = s:byte(p)
  if c < 0x80 then return 1 end
  local len, min
  if c >= 0xC2 and c <= 0xDF then
    len, min = 2, 0x80
  elseif c >= 0xE0 and c <= 0xEF then
    len, min = 3, 0x800
  elseif c >= 0xF0 and c <= 0xF4 then
    len, min = 4, 0x10000
  else
    return 1
  end
  if p + len - 1 > n then return 1 end
  local cp = band(c, 2 ^ (7 - len) - 1)
  for k = p + 1, p + len - 1 do
    local b = s:byte(k)
    if b < 0x80 or b > 0xBF then return 1 end
    cp = cp * 64 + (b - 0x80)
  end
  if cp < min or cp > 0x10FFFF or (cp >= 0xD800 and cp <= 0xDFFF) then
    return 1
  end
  return len
end

--- 0-based byte index of code point `idx` (0-based) in `s`. Out-of-range
--- indexes clamp to `#s`; an index inside a multi-byte code point clamps
--- forward to its end. Negative indexes are invalid (nil).
function M.byteindex(s, idx)
  local n = #s
  if idx ~= nil and idx < 0 then return nil end
  local count = 0
  local p = 1
  while p <= n do
    if idx ~= nil and count == idx then return p - 1 end
    local len = charlen(s, p, n)
    count = count + 1
    p = p + len
  end
  if idx == nil or idx < count then
    -- `idx` landed inside the last multi-byte code point (or is nil):
    -- clamp forward to its end.
    return n
  end
  return p - 1
end

--- Number of code points in `s`, or in `s:sub(1, idx)` when the 0-based byte
--- index `idx` is given.
function M.utfindex(s, idx)
  local n = #s
  local limit = n
  if idx ~= nil then
    if idx < 0 then return nil end
    if idx < n then limit = idx end
  end
  local count = 0
  local p = 1
  while p <= limit do
    -- A code point counts when it starts before `limit`, even if it extends
    -- past it (Neovim counts the byte at `idx` as part of its character).
    count = count + 1
    p = p + (charlen(s, p, n) or 1)
  end
  return count
end

return M
