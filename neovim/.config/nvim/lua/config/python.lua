-- Interpreter for the current file.
-- The nearest .venv or venv wins, then VIRTUAL_ENV, then python3 on PATH.

local function python_path()
  local name = vim.api.nvim_buf_get_name(0)
  local dir = vim.fn.fnamemodify(name ~= "" and name or vim.fn.getcwd(), ":p:h")
  while dir and dir ~= "" do
    for _, venv in ipairs({ ".venv", "venv" }) do
      local candidate = dir .. "/" .. venv .. "/bin/python"
      if vim.fn.executable(candidate) == 1 then
        return candidate
      end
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
  local virtual = os.getenv("VIRTUAL_ENV")
  if virtual and virtual ~= "" and vim.fn.executable(virtual .. "/bin/python") == 1 then
    return virtual .. "/bin/python"
  end
  return vim.fn.exepath("python3") ~= "" and vim.fn.exepath("python3") or "python3"
end

return python_path
