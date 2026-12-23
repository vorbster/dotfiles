-- Space r saves the current file and runs it in a bottom terminal.
-- That window is reused. A run that is still going is stopped first.
-- C and C++ are compiled beside the source, then the binary is executed.
-- Rust uses Cargo when a Cargo.toml is found above the file.

local python_path = require("config.python")

local term_buf = nil

local function quote(path)
  return vim.fn.shellescape(path)
end

local function compile_and_run(compiler, file)
  local out = vim.fn.fnamemodify(file, ":p:r")
  local script = string.format("%s -o %s %s && %s", compiler, quote(out), quote(file), quote(out))
  return { "sh", "-c", script }
end

local function has_ancestor(file, marker)
  local dir = vim.fn.fnamemodify(file, ":p:h")
  while dir and dir ~= "" do
    if vim.fn.filereadable(dir .. "/" .. marker) == 1 then
      return true
    end
    if dir == "/" then
      break
    end
    local parent = vim.fn.fnamemodify(dir, ":h")
    if parent == dir then
      break
    end
    dir = parent
  end
  return false
end

local runners = {
  python = function(file)
    return { python_path(), file }
  end,
  c = function(file)
    return compile_and_run("cc", file)
  end,
  cpp = function(file)
    return compile_and_run("c++", file)
  end,
  rust = function(file)
    if has_ancestor(file, "Cargo.toml") then
      return { "cargo", "run" }
    end
    return compile_and_run("rustc", file)
  end,
  go = function(file)
    return { "go", "run", file }
  end,
  javascript = function(file)
    return { "node", file }
  end,
  lua = function(file)
    return { "lua", file }
  end,
  sh = function(file)
    return { "sh", file }
  end,
  bash = function(file)
    return { "bash", file }
  end,
  zsh = function(file)
    return { "zsh", file }
  end,
}

local function stop(buf)
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  local job = vim.b[buf].terminal_job_id
  if job and job > 0 then
    pcall(vim.fn.jobstop, job)
  end
  if vim.api.nvim_buf_is_valid(buf) then
    pcall(vim.api.nvim_buf_delete, buf, { force = true })
  end
end

local function reuse_window()
  if not (term_buf and vim.api.nvim_buf_is_valid(term_buf)) then
    return nil
  end
  for _, win in ipairs(vim.fn.win_findbuf(term_buf)) do
    if vim.api.nvim_win_is_valid(win) then
      return win
    end
  end
  return nil
end

local function style(win)
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = "no"
  vim.wo[win].winfixheight = true
end

-- The terminal has to be an empty buffer. A previous run is stopped after
-- the window shows that buffer, so closing it does not take the window with it.
local function open_term(cmd, cwd)
  local origin = vim.api.nvim_get_current_win()
  local win = reuse_window()
  local empty = vim.api.nvim_create_buf(false, false)

  if win then
    local old = term_buf
    local job = vim.b[old].terminal_job_id
    term_buf = nil
    vim.api.nvim_win_set_buf(win, empty)
    if job and job > 0 then
      pcall(vim.fn.jobstop, job)
    end
    if vim.api.nvim_buf_is_valid(old) then
      pcall(vim.api.nvim_buf_delete, old, { force = true })
    end
  else
    stop(term_buf)
    term_buf = nil
    vim.api.nvim_set_current_win(origin)
    vim.cmd("botright 15split")
    win = vim.api.nvim_get_current_win()
    vim.api.nvim_win_set_buf(win, empty)
    vim.api.nvim_win_set_height(win, 15)
  end

  vim.api.nvim_set_current_win(win)
  local job = vim.fn.termopen(cmd, { cwd = cwd })
  term_buf = vim.api.nvim_get_current_buf()
  style(win)
  if job <= 0 then
    vim.notify("Could not run the file", vim.log.levels.ERROR)
  else
    vim.bo[term_buf].bufhidden = "wipe"
    vim.bo[term_buf].buflisted = false
  end

  if origin ~= win and vim.api.nvim_win_is_valid(origin) then
    vim.api.nvim_set_current_win(origin)
  end
end

local function run()
  local bufnr = vim.api.nvim_get_current_buf()
  if vim.bo[bufnr].buftype ~= "" then
    vim.notify("This buffer is not a file", vim.log.levels.WARN)
    return
  end

  local name = vim.api.nvim_buf_get_name(bufnr)
  if name == "" then
    vim.notify("Save the file before running it", vim.log.levels.WARN)
    return
  end

  local saved, err = pcall(vim.cmd.update)
  if not saved then
    vim.notify(tostring(err), vim.log.levels.ERROR)
    return
  end

  local ft = vim.bo[bufnr].filetype
  local build = runners[ft]
  if not build then
    local label = ft ~= "" and ft or "this buffer"
    vim.notify("No runner for " .. label, vim.log.levels.WARN)
    return
  end

  local file = vim.fn.fnamemodify(name, ":p")
  open_term(build(file), vim.fn.fnamemodify(file, ":h"))
end

return run
