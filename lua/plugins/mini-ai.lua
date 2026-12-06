-- The `w` and `e` text objects need Unicode-aware patterns (é, À, ’ ...).
-- mini.ai uses plain Lua patterns, which are byte-based, so we match with the
-- `luautf8` rock ourselves (see spider.lua) and hand back regions.
package.cpath = package.cpath .. ";" .. vim.fn.expand("~/.luarocks/lib/lua/5.1/?.so")

---Regions (byte columns, inclusive) of every match of `patterns` around the cursor.
local function utf8_regions(patterns, opts)
  local u = require("lua-utf8")
  local cur = vim.api.nvim_win_get_cursor(0)[1]
  local n = opts.n_lines or 50
  local first = math.max(1, cur - n)
  local last = math.min(vim.api.nvim_buf_line_count(0), cur + n)
  local regions = {}
  for lnum = first, last do
    local line = vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, true)[1]
    for _, pat in ipairs(patterns) do
      local init = 1
      while init <= u.len(line) do
        local s, e = u.find(line, pat, init)
        if not s then break end
        if e >= s then
          regions[#regions + 1] = {
            from = { line = lnum, col = u.offset(line, s) },
            to = { line = lnum, col = u.offset(line, e + 1) - 1 },
          }
          init = e + 1
        else
          init = s + 1
        end
      end
    end
  end
  return regions
end

return {
  "nvim-mini/mini.ai",
  opts = {
    custom_textobjects = {
      e = function(ai_type, id, opts) -- original word textobject
        if ai_type == "a" then
          return utf8_regions({
            "%f[%w_][%w_]+%s?",
            "%f[%p][^%w%s_]+%s?",
          }, opts)
        end
        if ai_type == "i" then
          local reg = MiniAi.find_textobject("a", id, opts)
          if reg then
            local line = vim.fn.getline(reg.from.line)
            local _, s = line:find("^%s*.", reg.from.col)
            local e = line:sub(1, reg.to.col):find(".%s?$")
            return vim.tbl_deep_extend("force", reg, { from = { col = s }, to = { col = e } })
          end
        end
      end,

      w = function(ai_type, id, opts) -- spider-like word textobject
        if ai_type == "a" then
          return utf8_regions({
            -- pattern, [^_]pattern_?
            "%f[%d_%-%.%,%s]%d+[_%-%.%,%s]?",
            "%f[%a_%-%.%,%s]%l+[_%-%.%,%s]?",
            "%f[%u_%-%.%,%s]%u%f[%A][_%-%.%,%s]?",
            "%f[%u_%-%.%,%s]%u%l+[_%-%.%,%s]?",
            "%f[%u_%-%.%,%s]%u%u+[_%-%.%,%s]?",
            "%f[%p_%-%.%,%s][^%w%s]+[_%-%.%,%s]?",
            -- __pattern
            "%f[_%-%.%,%s][_%-%.%,%s]+%d+",
            "%f[_%-%.%,%s][_%-%.%,%s]+%l+",
            "%f[_%-%.%,%s][_%-%.%,%s]+%u%f[%A]",
            "%f[_%-%.%,%s][_%-%.%,%s]+%u%l+",
            "%f[_%-%.%,%s][_%-%.%,%s]+%u%u+",
            "%f[%s]%s+[^%w%s]+",
          }, opts)
        end
        if ai_type == "i" then
          local reg = MiniAi.find_textobject("a", id, opts)
          if reg then
            local line = vim.fn.getline(reg.from.line)
            local _, s = line:find("^[_%-%.%,%s]*.", reg.from.col)
            local e = line:sub(1, reg.to.col):find(".[_%-%.%,%s]?$")
            return vim.tbl_deep_extend("force", reg, { from = { col = s }, to = { col = e } })
          end
        end
      end,
    },
  },
}
