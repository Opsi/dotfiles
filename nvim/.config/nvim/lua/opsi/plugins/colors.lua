return {
  {
    "neanias/everforest-nvim",
    version = false,
    lazy = false,
    priority = 1000, -- make sure to load this before all the other start plugins
    -- Optional; default configuration will be used if setup isn't called.
    config = function()
      require("everforest").setup({
        background = "hard",
        transparent_background_level = 2,
        italics = true,
        show_eob = true,
      })
      vim.cmd.colorscheme("everforest")
      -- since kitty terminal uses the same background color we change neovims bg-color
      -- a tiny bit. This prevents neovim from having a transparent background.
      -- I do not want a transparent background in neovim because it distracts.
      vim.api.nvim_set_hl(0, "Normal", { bg = "#2b3339" })
    end,
  },
}
