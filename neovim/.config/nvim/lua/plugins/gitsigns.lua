-- One sign column for git markers. Diagnostic signs stay off.
vim.opt.signcolumn = "yes:1"

require("gitsigns").setup({
  on_attach = function(bufnr)
    local gitsigns = require("gitsigns")

    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc, silent = true })
    end

    -- In a diff window these keys already jump between changes.
    map("n", "]c", function()
      if vim.wo.diff then
        vim.cmd.normal({ vim.v.count1 .. "]c", bang = true })
      else
        gitsigns.nav_hunk("next")
      end
    end, "Next hunk")
    map("n", "[c", function()
      if vim.wo.diff then
        vim.cmd.normal({ vim.v.count1 .. "[c", bang = true })
      else
        gitsigns.nav_hunk("prev")
      end
    end, "Previous hunk")

    map("n", "<leader>gs", gitsigns.stage_hunk, "Stage hunk")
    map("v", "<leader>gs", function()
      gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Stage hunk")
    map("n", "<leader>gr", gitsigns.reset_hunk, "Reset hunk")
    map("v", "<leader>gr", function()
      gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Reset hunk")
    map("n", "<leader>gp", gitsigns.preview_hunk, "Preview hunk")
    map("n", "<leader>gb", function()
      gitsigns.blame_line({ full = true })
    end, "Blame line")
  end,
})
