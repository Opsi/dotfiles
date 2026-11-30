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
          key = "<leader>Tp",
          sort_order = 10,
          jump_to_on_insert = "value",
          select_on_insert = true,
        },
        started = {
          style = { link = "Comment" },
          get_value = function()
            return os.date("%Y-%m-%dT%H:%M")
          end,
          key = "<leader>Ts",
          sort_order = 20,
        },
        done = {
          style = { link = "DiagnosticOk" },
          get_value = function()
            return os.date("%Y-%m-%dT%H:%M")
          end,
          key = "<leader>Td",
          on_add = function(todo)
            require("checkmate").set_todo_state(todo, "checked")
          end,
          on_remove = function(todo)
            require("checkmate").set_todo_state(todo, "unchecked")
          end,
          sort_order = 30,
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
          key = "<leader>Tu",
          sort_order = 40,
          jump_to_on_insert = "value",
          select_on_insert = true,
        },
      },
    },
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
