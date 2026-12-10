local utf8 = require("oplus.utf8")

describe("oplus.utf8", function()
  it("counts code points", function()
    assert.same(0, utf8.utfindex(""))
    assert.same(3, utf8.utfindex("abc"))
    assert.same(5, utf8.utfindex("a\255b\195\169c"))
    assert.same(7, utf8.utfindex("héllo ⏞"))
  end)

  it("counts code points up to a byte index", function()
    assert.same(1, utf8.utfindex("héllo ⏞", 1))
    assert.same(2, utf8.utfindex("héllo ⏞", 2))
    assert.same(2, utf8.utfindex("héllo ⏞", 3))
    assert.same(7, utf8.utfindex("héllo ⏞", 9))
  end)

  it("maps code point indexes to byte indexes", function()
    assert.same(0, utf8.byteindex("héllo ⏞", 0))
    assert.same(1, utf8.byteindex("héllo ⏞", 1))
    assert.same(3, utf8.byteindex("héllo ⏞", 2))
    assert.same(10, utf8.byteindex("héllo ⏞", 7))
  end)

  it("clamps out-of-range byte indexes", function()
    assert.same(10, utf8.byteindex("héllo ⏞", 8))
    assert.same(10, utf8.byteindex("héllo ⏞", 99))
    assert.same(10, utf8.byteindex("héllo ⏞", nil))
    assert.is_nil(utf8.byteindex("abc", -1))
  end)

  it("round-trips malformed bytes one byte at a time", function()
    local s = "\255\254\253\128\226\130"
    for i = 0, #s do
      local byte = utf8.byteindex(s, utf8.utfindex(s, i))
      assert.truthy(byte <= i and i - byte < 4, "clamped near " .. i)
    end
    assert.same(#s, utf8.utfindex(s))
  end)

  it("treats overlong and surrogate sequences as single bytes", function()
    assert.same(2, utf8.utfindex("\192\128"))
    assert.same(3, utf8.utfindex("\237\160\128"))
    assert.same(4, utf8.utfindex("\244\144\128\128"))
  end)
end)
