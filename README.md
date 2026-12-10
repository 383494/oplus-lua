# oplus

A standalone Lua library that turns tree-sitter math trees into 2D character
art. Extracted from [`nabla.nvim`](https://github.com/jbyuki/nabla.nvim): the
Neovim plugin keeps buffer, cursor, popup, highlight and conceal logic, while
`oplus` is the rendering core with no Neovim dependency.

Input is a math node from any tree-sitter grammar plus a text accessor;
output is a drawing made of text lines and per-cell semantic kinds (number,
symbol, operator, parenthesis, variable) that a consumer can colorize.

Requires Lua 5.1+ or LuaJIT.

## Install

With LuaRocks:

```sh
luarocks install oplus
```

Or copy the `lua/` directory somewhere on your `package.path`, e.g.:

```lua
package.path = "/path/to/oplus/lua/?.lua;" .. package.path
```

## Quick start

```lua
local oplus = require("oplus")

local drawing = oplus.render(math_node, {
  lang = "latex",
  text = function(node)
    return source:sub(node:start_byte() + 1, node:end_byte())
  end,
})
print(tostring(drawing))
```

`math_node` is a tree-sitter math node implementing the Node contract below,
and `source` is the full text it was parsed from.

## License

GPL-3.0-or-later. See [`LICENSE`](LICENSE).

oplus is derived from [`nabla.nvim`](https://github.com/jbyuki/nabla.nvim),
which is MIT-licensed (Copyright (c) 2020 jbyuki); that notice is retained in
`LICENSE`.
