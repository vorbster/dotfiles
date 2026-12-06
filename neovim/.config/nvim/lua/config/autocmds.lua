-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Avante's ACP agent writes files itself. Neovim otherwise reloads them only on
-- FocusGained, so buffers that are already open keep the old text.
local reload_group = vim.api.nvim_create_augroup("reload_external_edits", { clear = true })
local watchers = {} ---@type table<integer, uv.uv_fs_event_t>
local ignore_until = {} ---@type table<integer, integer>

local function can_reload(bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return false
  end
  if vim.bo[bufnr].buftype ~= "" or vim.bo[bufnr].modified or vim.api.nvim_buf_get_name(bufnr) == "" then
    return false
  end
  if vim.fn.getcmdwintype() ~= "" then
    return false
  end
  local mode = vim.fn.mode()
  if mode == "c" or mode:find("[orx]") then
    return false
  end
  -- Don't yank the buffer out from under an insert that hasn't edited it yet.
  if mode:find("^[iR]") and vim.api.nvim_get_current_buf() == bufnr then
    return false
  end
  return (ignore_until[bufnr] or 0) <= vim.uv.hrtime()
end

local function reload_buffer(bufnr)
  if not can_reload(bufnr) then
    return
  end
  pcall(vim.cmd, { cmd = "checktime", args = { bufnr }, mods = { silent = true, emsg_silent = true } })
end

local function stop_watch(bufnr)
  local handle = watchers[bufnr]
  if not handle then
    return
  end
  watchers[bufnr] = nil
  if not handle:is_closing() then
    handle:stop()
    handle:close()
  end
end

local function watch_buffer(bufnr)
  if watchers[bufnr] or not vim.api.nvim_buf_is_valid(bufnr) or vim.bo[bufnr].buftype ~= "" then
    return
  end
  local path = vim.api.nvim_buf_get_name(bufnr)
  if path == "" then
    return
  end
  local stat = vim.uv.fs_stat(path)
  if not stat or stat.type ~= "file" then
    return
  end

  local handle = vim.uv.new_fs_event()
  if not handle then
    return
  end
  -- Atomic writes replace the inode, which drops the watch. Re-arm on each event.
  local ok = handle:start(path, {}, function()
    vim.schedule(function()
      stop_watch(bufnr)
      vim.defer_fn(function()
        reload_buffer(bufnr)
        watch_buffer(bufnr)
      end, 80)
    end)
  end)
  if not ok then
    if not handle:is_closing() then
      handle:close()
    end
    return
  end
  watchers[bufnr] = handle
end

vim.api.nvim_create_autocmd("FileChangedShell", {
  group = reload_group,
  callback = function(args)
    local bufnr = args.buf
    if vim.bo[bufnr].buftype ~= "" or (ignore_until[bufnr] or 0) > vim.uv.hrtime() then
      vim.v.fcs_choice = ""
      return
    end
    -- Unsaved edits stay put. Focus checks still ask before replacing them.
    if vim.bo[bufnr].modified then
      vim.v.fcs_choice = "ask"
      return
    end
    vim.v.fcs_choice = "reload"
  end,
})

vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile", "BufFilePost", "BufWinEnter" }, {
  group = reload_group,
  callback = function(args)
    watch_buffer(args.buf)
  end,
})

vim.api.nvim_create_autocmd("BufWritePost", {
  group = reload_group,
  callback = function(args)
    -- Ignore the watch event caused by our own write.
    ignore_until[args.buf] = vim.uv.hrtime() + 500 * 1000000
    stop_watch(args.buf)
    watch_buffer(args.buf)
  end,
})

vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
  group = reload_group,
  callback = function(args)
    ignore_until[args.buf] = nil
    stop_watch(args.buf)
  end,
})

for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(bufnr) then
    watch_buffer(bufnr)
  end
end

local reload_timer = vim.uv.new_timer()
reload_timer:start(1000, 1000, function()
  vim.schedule(function()
    for bufnr in pairs(watchers) do
      reload_buffer(bufnr)
    end
  end)
end)
