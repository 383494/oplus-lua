local latex = require("oplus.latex")
local ascii = require("oplus.ascii")
local fixture = require("test.support.fixture")

local here = (debug.getinfo(1, "S").source:gsub("^@", "")):match("^(.*)/test/")
local root = os.getenv("OPLUS_ROOT") or here or "."

describe("oplus.latex (handwritten parser)", function()
  for _, path in ipairs(fixture.paths(root .. "/test/fixtures/cases")) do
    local name = path:match("([^/]+)%.txt$")
    it(name, function()
      local input, expected = fixture.read(path)
      local exp = latex.parse_all(input)
      local g = ascii.to_ascii({ exp }, 1)
      local got = {}
      for line in tostring(g):gmatch("([^\n]*)\n?") do
        if line ~= "" or got[#got] ~= nil then got[#got + 1] = line end
      end
      while #got > 0 and got[#got] == "" do table.remove(got) end
      local want = {}
      for _, l in ipairs(expected) do want[#want + 1] = l end
      assert.same(want, got, name)
    end)
  end
end)
