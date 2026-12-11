return {
  {
    -- code action picker with diff preview
    "rachartier/tiny-code-action.nvim",
    dependencies = { "nvim-telescope/telescope.nvim" },
    event = "LspAttach",
    opts = {
      backend = "vim",
      picker = "telescope",
    },
  },
}
