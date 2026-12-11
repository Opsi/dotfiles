return {
  {
    -- line/range review comments, exported as markdown for AI handoff
    "choplin/code-review.nvim",
    cmd = {
      "CodeReviewComment",
      "CodeReviewShowComment",
      "CodeReviewList",
      "CodeReviewPreview",
      "CodeReviewSave",
      "CodeReviewCopy",
      "CodeReviewClear",
      "CodeReviewDeleteComment",
    },
    keys = {
      { "<leader>rc", ":CodeReviewComment<CR>", mode = { "n", "x" }, desc = "Review [c]omment" },
      { "<leader>rs", "<cmd>CodeReviewShowComment<CR>", desc = "Review [s]how comment" },
      { "<leader>rl", "<cmd>CodeReviewList<CR>", desc = "Review [l]ist" },
      { "<leader>rp", "<cmd>CodeReviewPreview<CR>", desc = "Review [p]review" },
      { "<leader>ry", "<cmd>CodeReviewCopy<CR>", desc = "Review [y]ank" },
      { "<leader>rw", "<cmd>CodeReviewSave<CR>", desc = "Review [w]rite" },
      { "<leader>rd", "<cmd>CodeReviewDeleteComment<CR>", desc = "Review [d]elete comment" },
      { "<leader>rX", "<cmd>CodeReviewClear<CR>", desc = "Review clear" },
    },
    opts = {
      keymaps = false,
      ui = {
        preview = { split = "float" },
      },
      output = { format = "detailed" },
      comment = {
        storage = { backend = "memory" },
        auto_copy_on_add = false,
      },
    },
  },
}
