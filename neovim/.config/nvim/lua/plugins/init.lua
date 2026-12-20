-- Download Avante's prebuilt Rust libraries on install and update.
-- Plain `make` fetches the release archive. Source builds need cargo.
-- Parser revisions are pinned by nvim-treesitter, so refresh them on update.
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local spec = ev.data.spec
    if not spec then
      return
    end
    if ev.data.kind ~= "install" and ev.data.kind ~= "update" then
      return
    end

    if spec.name == "avante.nvim" then
      local result = vim.system({ "make" }, { cwd = ev.data.path }):wait()
      if result.code ~= 0 then
        local err = (result.stderr or "") .. (result.stdout or "")
        vim.schedule(function()
          vim.notify("avante.nvim build failed:\n" .. err, vim.log.levels.ERROR)
        end)
      end
      return
    end

    if spec.name == "nvim-treesitter" and ev.data.kind == "update" then
      local ok, ts = pcall(require, "nvim-treesitter")
      if ok then
        ts.update():wait(300000)
      end
    end
  end,
})

-- The plugin reads this while it loads. The maps live in keymaps.lua and use
-- <cmd>, so the command box stays closed.
vim.g.tmux_navigator_no_mappings = 1

-- Inside tmux, vim-tpipeline copies lualine into the tmux bar and hides the
-- one in Neovim. It reads these before it loads. Outside tmux it does nothing.
-- clearstl drops the per-window line lualine would otherwise keep.
-- restore puts the tmux session and host text back when Neovim leaves.
vim.g.tpipeline_clearstl = 1
vim.g.tpipeline_restore = 1

-- Built-in plugin manager. load must be true here: during init.lua the
-- default is false, which skips plugin/ scripts (same as :packadd!).
vim.pack.add({
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/nvim-tree/nvim-tree.lua",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/ColinKennedy/mega.logging",
  "https://github.com/ColinKennedy/mega.cmdparse",
  "https://github.com/MeanderingProgrammer/render-markdown.nvim",
  { src = "https://github.com/avante-corp/avante.nvim", version = "v0.5.0" },
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/mason-org/mason-lspconfig.nvim",
  "https://github.com/mfussenegger/nvim-dap",
  "https://github.com/nvim-neotest/nvim-nio",
  "https://github.com/rcarriga/nvim-dap-ui",
  "https://github.com/theHamsta/nvim-dap-virtual-text",
  "https://github.com/jay-babu/mason-nvim-dap.nvim",
  "https://github.com/sindrets/diffview.nvim",
  "https://github.com/nvim-treesitter/nvim-treesitter",
  -- main matches nvim-treesitter. The default branch is the frozen master.
  { src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", version = "main" },
  "https://github.com/folke/ts-comments.nvim",
  "https://github.com/folke/tokyonight.nvim",
  "https://github.com/nvim-telescope/telescope.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/kdheepak/lazygit.nvim",
  "https://github.com/nvim-lualine/lualine.nvim",
  "https://github.com/vimpostor/vim-tpipeline",
  "https://github.com/nvim-mini/mini.nvim",
  "https://github.com/folke/noice.nvim",
  -- Ctrl-h/j/k/l move between Neovim windows and tmux panes.
  "https://github.com/christoomey/vim-tmux-navigator",
}, { confirm = false, load = true })

-- Leave g:tpipeline_fillchar at the plugin default (U+0378). Neovim 0.13
-- rejects the old ASCII unit separator, and "~" is a Vim pattern atom, so
-- vim.fn.split() raises E33 on VimEnter.

require("plugins.tokyonight")
require("plugins.which-key")
require("plugins.nvim-tree")
require("plugins.avante")
require("plugins.lsp")
require("plugins.dap")
require("plugins.diffview")
require("plugins.treesitter")
require("plugins.ts-comments")
require("plugins.textobjects")
require("plugins.telescope")
require("plugins.gitsigns")
require("plugins.lualine")
require("plugins.mini")
require("plugins.noice")
