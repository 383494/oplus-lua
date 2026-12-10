-- Reading `.txt` fixtures: input lines before a `---` separator, expected
-- drawing lines after it (same format as nabla.nvim/test/cases).

local M = {}

function M.read(path)
  local input, output, in_input = {}, {}, true
  for line in io.lines(path) do
    if in_input and line:match("^%-%-%-") then
      in_input = false
    elseif in_input then
      input[#input + 1] = line
    else
      output[#output + 1] = line
    end
  end
  return table.concat(input, " "), output
end

function M.paths(dir)
  local out = {}
  local p = io.popen('ls "' .. dir .. '"')
  if not p then return out end
  for name in p:lines() do
    if name:match("%.txt$") then out[#out + 1] = dir .. "/" .. name end
  end
  p:close()
  table.sort(out)
  return out
end

return M
