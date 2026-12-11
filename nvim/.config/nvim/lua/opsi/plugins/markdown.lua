return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = "markdown",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    ---@module "render-markdown"
    ---@type render.md.UserConfig
    opts = {
      bullet = {
        -- Cycle through heading colors per nesting level.
        highlight = {
          "RenderMarkdownH1",
          "RenderMarkdownH2",
          "RenderMarkdownH3",
          "RenderMarkdownH4",
          "RenderMarkdownH5",
          "RenderMarkdownH6",
        },
      },
      -- Checkmate handles checkbox rendering.
      checkbox = { enabled = false },
      completions = {
        lsp = { enabled = true },
      },
    },
  },
  {
    "bngarren/checkmate.nvim",
    ft = "markdown",
    opts = {
      files = { "*.md" },
      linter = { enabled = false },
      keys = {
        ["<leader>mn"] = { rhs = "<cmd>Checkmate create<CR>", desc = "new todo item", modes = { "n", "v" } },
        ["<leader>ma"] = { rhs = "<cmd>Checkmate archive<CR>", desc = "Archive checked todos", modes = { "n" } },
        ["<leader>mf"] = {
          rhs = function()
            require("checkmate").select_todo({ filter = { states = { "unchecked" } } })
          end,
          desc = "Find open todos in file",
          modes = { "n" },
        },
        ["<leader>mF"] = {
          rhs = function()
            require("telescope.builtin").grep_string({
              prompt_title = "Open todos (cwd)",
              search = [=[^\s*[-*+] \[ \]]=],
              use_regex = true,
              additional_args = { "--glob", "*.md" },
            })
          end,
          desc = "Find open todos in cwd",
          modes = { "n" },
        },
        ["<leader>mR"] = {
          rhs = "<cmd>Checkmate remove_all_metadata<CR>",
          desc = "Remove all todo tags",
          modes = { "n", "v" },
        },
      },
      list_continuation = {
        keys = {
          ["<CR>"] = function()
            require("checkmate").create({ position = "below", indent = false })
          end,
          ["<C-CR>"] = function()
            require("checkmate").create({ position = "below", indent = true })
          end,
        },
      },
      metadata = {
        prio = {
          style = function(context)
            local value = tonumber(context.value)

            if not value or value < 0 or value > 100 then
              return vim.api.nvim_get_hl(0, {
                name = "Normal",
                link = false,
              })
            end

            local group
            if value >= 67 then
              group = "DiagnosticError" -- high
            elseif value >= 34 then
              group = "DiagnosticWarn" -- medium
            else
              group = "DiagnosticInfo" -- low
            end

            return vim.api.nvim_get_hl(0, {
              name = group,
              link = false,
            })
          end,
          get_value = function()
            return "50"
          end,
          key = "<leader>mp",
          sort_order = 10,
          jump_to_on_insert = "value",
          select_on_insert = true,
        },
        started = {
          style = { link = "Comment" },
          get_value = function()
            return os.date("%Y-%m-%dT%H:%M")
          end,
          key = "<leader>ms",
          sort_order = 20,
        },
        done = {
          style = { link = "DiagnosticOk" },
          get_value = function()
            return os.date("%Y-%m-%dT%H:%M")
          end,
          key = "<leader>md",
          on_add = function(todo)
            require("checkmate").set_todo_state(todo, "checked")
          end,
          on_remove = function(todo)
            require("checkmate").set_todo_state(todo, "unchecked")
          end,
          sort_order = 30,
        },
        cancel = {
          style = { link = "Comment" },
          get_value = function()
            return os.date("%Y-%m-%dT%H:%M")
          end,
          key = "<leader>mc",
          on_add = function(todo)
            require("checkmate").set_todo_state(todo, "checked")
          end,
          on_remove = function(todo)
            require("checkmate").set_todo_state(todo, "unchecked")
          end,
          sort_order = 35,
        },
        due = {
          style = function(context)
            local year, month, day = context.value:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")

            if not year then
              return { link = "Normal" }
            end

            local due = os.time({
              year = tonumber(year),
              month = tonumber(month),
              day = tonumber(day),
            })

            local days_left = math.floor((due - os.time()) / 86400)
            local group = days_left < 0 and "DiagnosticError" or days_left <= 7 and "DiagnosticWarn" or "DiagnosticInfo"

            return { link = group }
          end,
          get_value = function()
            return os.date("%Y-%m-%d")
          end,
          key = { "<leader>mu", "Toggle @due" },
          sort_order = 40,
          jump_to_on_insert = "value",
          select_on_insert = true,
        },
      },
    },
    config = function(_, opts)
      -- Drop default tags (@priority, @started, @done): only tags defined here exist.
      require("checkmate.config.defaults").metadata = {}
      require("checkmate").setup(opts)
    end,
    init = function()
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("opsi-markdown", {}),
        pattern = "markdown",
        callback = function(ev)
          vim.opt_local.shiftwidth = 2
          vim.keymap.set({ "n", "i" }, "<C-Space>", function()
            require("checkmate").toggle()
          end, {
            buffer = ev.buf,
            desc = "Toggle todo item",
          })
        end,
      })
    end,
  },
}
