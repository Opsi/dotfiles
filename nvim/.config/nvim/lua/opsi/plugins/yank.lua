-- yank helpers (no real plugin, `virtual` keeps lazy from installing anything)

local function yank(text)
  vim.fn.setreg("+", text)
  vim.notify("Yanked: " .. (text:match("^[^\n]*") or text), vim.log.levels.INFO)
end

local function yank_path(modifier)
  return function()
    local path = vim.fn.expand("%" .. modifier)
    if path == "" then
      return vim.notify("Buffer has no file", vim.log.levels.WARN)
    end
    yank(path .. "#L" .. vim.fn.line("."))
  end
end

local function yank_codeblock()
  local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
  local block = "```" .. vim.bo.filetype .. "\n" .. table.concat(lines, "\n") .. "\n```"
  vim.fn.setreg("+", block)
  vim.notify("Yanked " .. #lines .. " line(s) as codeblock", vim.log.levels.INFO)
end

return {
  {
    "yank",
    virtual = true,
    keys = {
      { "<leader>yf", yank_path(":."), desc = "[y]ank relative [f]ile path" },
      { "<leader>ya", yank_path(":p"), desc = "[y]ank [a]bsolute file path" },
      { "<leader>yc", yank_codeblock, mode = "x", desc = "[y]ank as markdown [c]odeblock" },
    },
  },
}
