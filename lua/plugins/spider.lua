-- UTF-8 support: nvim-spider uses the `luautf8` rock when available
-- (installed with `luarocks --lua-version 5.1 --local install luautf8`).
-- That makes %w/%l/%u/%p Unicode-aware (é, À, ’ ...), so spider's default
-- patterns work as-is.
package.cpath = package.cpath .. ";" .. vim.fn.expand("~/.luarocks/lib/lua/5.1/?.so")

return {
  {
    "chrisgrieser/nvim-spider",
    lazy = true,
    opts = {
      skipInsignificantPunctuation = true,
      subwordMovement = true,
      consistentOperatorPending = false, -- see the README for details
      customPatterns = {}, -- see the README for details
    },

    keys = {
      { "w", "<cmd>lua require('spider').motion('w')<CR>", mode = { "n", "o", "x" } },
      { "e", "<cmd>lua require('spider').motion('e')<CR>", mode = { "n", "o", "x" } },
      { "b", "<cmd>lua require('spider').motion('b')<CR>", mode = { "n", "o", "x" } },
      { "ge", "<cmd>lua require('spider').motion('ge')<CR>", mode = { "n", "o", "x" } },
    },
  },
}
