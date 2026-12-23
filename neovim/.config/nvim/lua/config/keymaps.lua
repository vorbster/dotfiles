-- Every language-server action is Space l.
-- These built-in maps are cleared so the actions live on that prefix.
local function unmap(mode, lhs)
  pcall(vim.keymap.del, mode, lhs)
end

unmap("n", "grn")
unmap({ "n", "x" }, "gra")
unmap("n", "grr")
unmap("n", "gri")
unmap("n", "grt")
unmap("n", "grx")
unmap("n", "gO")
unmap("i", "<C-S>")
unmap("s", "<C-S>")
unmap("n", "]d")
unmap("n", "[d")
unmap("n", "]D")
unmap("n", "[D")
unmap("n", "<C-W>d")
unmap("n", "<C-W><C-D>")

-- A mapping for K keeps the language server from binding hover here.
-- Space l h is hover. K stays the usual keyword lookup.
vim.keymap.set("n", "K", function()
  local count = vim.v.count
  vim.cmd.normal({ (count > 0 and count or "") .. "K", bang = true })
end, { desc = "Keyword lookup" })

local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { desc = desc, silent = true })
end

-- Move through the completion menu, then accept the highlighted item.
-- Accepting with CTRL-Y applies the language server's snippet and edits.
vim.keymap.set("i", "<Tab>", function()
  return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true, silent = true, desc = "Next completion" })

vim.keymap.set("i", "<S-Tab>", function()
  return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true, silent = true, desc = "Previous completion" })

vim.keymap.set("i", "<CR>", function()
  if vim.fn.pumvisible() == 1 and vim.fn.complete_info().selected ~= -1 then
    return "<C-y>"
  end
  return "<CR>"
end, { expr = true, silent = true, desc = "Accept completion" })

vim.keymap.set("i", "<C-Space>", function()
  vim.lsp.completion.get()
end, { silent = true, desc = "Show completions" })

-- Line the diagnostic is drawn on. A server can report a range past the
-- end of the buffer; Neovim then draws that error on the last line.
local function displayed_range(diagnostic)
  local first = diagnostic.lnum
  local last = diagnostic.end_lnum or first
  local ns = diagnostic.namespace and vim.diagnostic.get_namespace(diagnostic.namespace)
  local location_ns = ns and ns.user_data and ns.user_data.location_ns
  if diagnostic._extmark_id and location_ns and diagnostic.bufnr then
    local mark = vim.api.nvim_buf_get_extmark_by_id(
      diagnostic.bufnr,
      location_ns,
      diagnostic._extmark_id,
      { details = true }
    )
    if mark[1] and mark[3] then
      first = mark[1]
      last = mark[3].end_row or first
    end
  end
  return first, last
end

-- Space l a asks the language server for fixes and other code actions.
-- The request covers the whole line, so a warning shown on the line is
-- included wherever the cursor sits. Diagnostics drawn past the end of
-- the buffer are included from the line Neovim displays them on.
local function suggest_fix()
  local bufnr = vim.api.nvim_get_current_buf()
  local mode = vim.api.nvim_get_mode().mode
  local line_start, line_end
  if mode == "v" or mode == "V" or mode == "\22" then
    local from = vim.fn.getpos("v")
    local to = vim.fn.getpos(".")
    line_start = math.min(from[2], to[2]) - 1
    line_end = math.max(from[2], to[2]) - 1
  else
    line_start = vim.api.nvim_win_get_cursor(0)[1] - 1
    line_end = line_start
  end

  local on_screen = {}
  for _, diagnostic in ipairs(vim.diagnostic.get(bufnr)) do
    local first, last = displayed_range(diagnostic)
    if last >= line_start and first <= line_end then
      on_screen[#on_screen + 1] = diagnostic
    end
  end

  local opts = {
    context = {
      diagnostics = vim.lsp.diagnostic.from(on_screen),
    },
  }
  if line_start == line_end then
    local text = vim.api.nvim_buf_get_lines(bufnr, line_start, line_end + 1, false)[1] or ""
    opts.range = {
      start = { line_start + 1, 0 },
      ["end"] = { line_start + 1, #text },
    }
  end

  vim.lsp.buf.code_action(opts)
end

map({ "n", "x" }, "<leader>la", suggest_fix, "Suggest fix")
map("n", "<leader>ld", vim.lsp.buf.definition, "Go to definition")
map("n", "<leader>lD", vim.lsp.buf.declaration, "Go to declaration")
map("n", "<leader>lt", vim.lsp.buf.type_definition, "Go to type definition")
map("n", "<leader>li", vim.lsp.buf.implementation, "Go to implementation")
map("n", "<leader>lr", vim.lsp.buf.rename, "Rename")
map("n", "<leader>lR", vim.lsp.buf.references, "References")
map("n", "<leader>lh", vim.lsp.buf.hover, "Hover")
map("n", "<leader>ls", vim.lsp.buf.signature_help, "Signature help")
map("n", "<leader>lx", vim.lsp.codelens.run, "Run code lens")
map("n", "<leader>lo", vim.lsp.buf.document_symbol, "Document symbols")

-- Diagnostics for the current buffer.
map("n", "<leader>ll", function()
  vim.diagnostic.setloclist({ open = true })
end, "List diagnostics")
map("n", "<leader>ln", function()
  vim.diagnostic.jump({ count = vim.v.count1 })
end, "Next diagnostic")
map("n", "<leader>lp", function()
  vim.diagnostic.jump({ count = -vim.v.count1 })
end, "Previous diagnostic")
map("n", "<leader>lN", function()
  vim.diagnostic.jump({ count = vim._maxint, wrap = false })
end, "Last diagnostic")
map("n", "<leader>lP", function()
  vim.diagnostic.jump({ count = -vim._maxint, wrap = false })
end, "First diagnostic")
map("n", "<leader>lf", vim.diagnostic.open_float, "Show diagnostic")
map("n", "<leader>lF", function()
  vim.lsp.buf.format({ timeout_ms = 3000 })
end, "Format buffer")

-- Move between Neovim windows and tmux panes.
vim.keymap.set("n", "<C-h>", "<cmd>TmuxNavigateLeft<cr>", { desc = "Go to the left pane", silent = true })
vim.keymap.set("n", "<C-j>", "<cmd>TmuxNavigateDown<cr>", { desc = "Go to the down pane", silent = true })
vim.keymap.set("n", "<C-k>", "<cmd>TmuxNavigateUp<cr>", { desc = "Go to the up pane", silent = true })
vim.keymap.set("n", "<C-l>", "<cmd>TmuxNavigateRight<cr>", { desc = "Go to the right pane", silent = true })
vim.keymap.set("n", "<C-\\>", "<cmd>TmuxNavigatePrevious<cr>", { desc = "Go to the previous pane", silent = true })

-- Space g g opens Lazygit for the current project in a floating window.
vim.keymap.set("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "Lazygit", silent = true })

-- Space f f lists files under the working directory, including hidden
-- ones. Space f g searches their contents. Ignored files stay out.
vim.keymap.set("n", "<leader>ff", function()
  require("telescope.builtin").find_files()
end, { desc = "Find files", silent = true })

vim.keymap.set("n", "<leader>fg", function()
  require("telescope.builtin").live_grep()
end, { desc = "Grep", silent = true })

-- Space e toggles the file explorer and jumps to the current file.
vim.keymap.set("n", "<leader>e", function()
  require("nvim-tree.api").tree.toggle({ find_file = true, focus = true })
end, { desc = "Toggle file explorer", silent = true })

-- Space a a opens the Avante chat sidebar without sending a question.
-- Set after avante.setup so this replaces the default ask binding.
vim.keymap.set({ "n", "v" }, "<leader>aa", "<Plug>(AvanteChat)", {
  desc = "avante: chat",
  silent = true,
})

-- Space r saves the file and runs it in a bottom terminal.
vim.keymap.set("n", "<leader>r", require("config.run"), { desc = "Run file", silent = true })
