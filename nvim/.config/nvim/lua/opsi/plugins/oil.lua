return {
  {
    "stevearc/oil.nvim",
    ---@module 'oil'
    ---@type oil.SetupOpts
    opts = {
      view_options = {
        show_hidden = true,
      },
      win_options = {
        -- room for oil-git-status (index + worktree)
        signcolumn = "yes:2",
      },
      lsp_file_methods = {
        -- save all LSP-refactored buffers
        autosave_changes = true,
      },
      keymaps = {
        -- keep window navigation from core/keymaps.lua
        ["<C-h>"] = false,
        ["<C-l>"] = false,
        ["R"] = "actions.refresh",
      },
      skip_confirm_for_simple_edits = true,
    },
    dependencies = { "nvim-tree/nvim-web-devicons" },
    -- Lazy loading is not recommended because it is very tricky to make it work correctly in all situations.
    lazy = false,
    keys = {
      {
        "-",
        function()
          require("oil").open(nil, { preview = {} })
        end,
        desc = "Oil",
      },
    },
  },
  {
    "refractalize/oil-git-status.nvim",
    dependencies = { "stevearc/oil.nvim" },
    config = true,
  },
}
