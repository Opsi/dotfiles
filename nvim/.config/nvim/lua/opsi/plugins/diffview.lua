-- Diff views for local changes, file history and reviewing (GitLab) MRs
local close = { "n", "q", "<cmd>DiffviewClose<CR>", { desc = "Close diffview" } }

return {
  {
    "dlyongemallo/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<CR>", desc = "git [d]iff working tree" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", desc = "git file [h]istory" },
      { "<leader>gH", "<cmd>DiffviewFileHistory<CR>", desc = "git repo [H]istory" },
    },
    opts = {
      view = {
        default = { layout = "diff2_horizontal" },
      },
      file_panel = {
        listing_style = "tree",
      },
      keymaps = {
        view = { close },
        file_panel = { close },
        file_history_panel = { close },
      },
    },
  },
}
