local M = {}

local root = vim.fs.normalize(vim.fn.expand("~/projects/secondbrain"))

local placeholders = {
  created_at = function(ctx)
    return vim.fn.strftime("%Y-%m-%dT%H:%M", ctx.timestamp)
  end,
}

local function canonical(path)
  return vim.uv.fs_realpath(path) or vim.fs.normalize(path)
end

local function within(path, directory)
  return path == directory or path:sub(1, #directory + 1) == directory .. "/"
end

local function in_secondbrain(path)
  path = canonical(path)
  local base = canonical(root)

  return within(path, base) and not within(path, base .. "/.luasnippets")
end

local function local_oil_path(url)
  if type(url) ~= "string" then
    return nil
  end

  -- Only the local filesystem adapter, not SSH or trash.
  return url:match("^oil://(/.*)$")
end

local function notify_error(message)
  vim.notify("secondbrain: " .. tostring(message), vim.log.levels.ERROR)
end

local function read_file(path)
  local file, err = io.open(path, "rb")
  assert(file, err)

  local contents, read_err = file:read("*a")
  file:close()

  assert(contents, read_err)
  return contents
end

local function render(template, path)
  local ctx = {
    path = path,
    directory = vim.fs.dirname(path),
    filename = vim.fs.basename(path),
    timestamp = os.time(),
  }

  return (
    template:gsub("{{%s*([%w_]+)%s*}}", function(name)
      local provider = placeholders[name]

      assert(provider, "Unknown skeleton placeholder: " .. name)

      if type(provider) == "function" then
        return tostring(provider(ctx))
      end

      return tostring(provider)
    end)
  )
end

local function seed(path)
  path = canonical(path)

  if not in_secondbrain(path) then
    return
  end

  if not path:lower():match("%.md$") then
    return
  end

  if vim.fs.basename(path) == "skeleton.md" then
    return
  end

  local stat = vim.uv.fs_stat(path)
  if not stat or stat.type ~= "file" or stat.size ~= 0 then
    return
  end

  -- Only look beside the new note; never search parent folders.
  local skeleton = vim.fs.joinpath(vim.fs.dirname(path), "skeleton.md")

  local skeleton_stat = vim.uv.fs_stat(skeleton)
  if not skeleton_stat or skeleton_stat.type ~= "file" then
    return
  end

  -- Do not interfere with an already edited buffer.
  local bufnr = vim.fn.bufnr(path)
  local loaded = bufnr ~= -1 and vim.api.nvim_buf_is_loaded(bufnr)

  if loaded then
    if vim.bo[bufnr].modified then
      return
    end

    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

    if #lines ~= 1 or lines[1] ~= "" then
      return
    end
  end

  -- Render before opening the destination for writing.
  local contents = render(read_file(skeleton), path)

  -- r+b requires an existing file and does not truncate it.
  local file, open_err = io.open(path, "r+b")
  assert(file, open_err)

  -- Recheck immediately before writing.
  local size, seek_err = file:seek("end")
  if size == nil then
    file:close()
    error(seek_err)
  end

  if size ~= 0 then
    file:close()
    return
  end

  local position, rewind_err = file:seek("set", 0)
  if position == nil then
    file:close()
    error(rewind_err)
  end

  local written, write_err = file:write(contents)
  local closed, close_err = file:close()

  assert(written, write_err)
  assert(closed, close_err)

  -- Usually the note has not been opened yet. If it has,
  -- refresh its unmodified buffer from disk.
  if loaded and vim.api.nvim_buf_is_valid(bufnr) then
    vim.api.nvim_buf_call(bufnr, function()
      vim.cmd("checktime")
    end)
  end
end

---Whether shared secondbrain snippets apply to this buffer.
function M.snippet_scope()
  local bufnr = vim.api.nvim_get_current_buf()
  local ft = vim.bo[bufnr].filetype

  if ft == "oil" then
    local name = vim.api.nvim_buf_get_name(bufnr)
    if not local_oil_path(name) then
      return false
    end

    local directory = require("oil").get_current_dir(bufnr)
    return directory ~= nil and in_secondbrain(directory)
  end

  if ft ~= "markdown" then
    return false
  end

  local path = vim.api.nvim_buf_get_name(bufnr)
  return path ~= "" and in_secondbrain(path)
end

---Load the shared collection after LuaSnip has been configured.
function M.setup_snippets()
  require("luasnip.loaders.from_lua").load({
    lazy_paths = {
      vim.fs.joinpath(root, ".luasnippets"),
    },
    fs_event_providers = {
      autocmd = true,
      libuv = false,
    },
  })
end

---Register Oil-only skeleton seeding.
---@param opts? { placeholders?: table<string, string|function> }
function M.setup(opts)
  opts = opts or {}

  placeholders = vim.tbl_extend("force", placeholders, opts.placeholders or {})

  local group = vim.api.nvim_create_augroup("SecondbrainSkeletons", { clear = true })

  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "OilActionsPost",
    callback = function(event)
      local data = event.data or {}

      -- A failed batch may have completed only some operations.
      -- Conservatively skip seeding the entire batch.
      if data.err then
        return
      end

      for _, action in ipairs(data.actions or {}) do
        if action.type == "create" and action.entry_type == "file" then
          local path = local_oil_path(action.url)

          if path then
            local ok, err = pcall(seed, path)
            if not ok then
              notify_error(err)
            end
          end
        end
      end
    end,
  })
end

return M
