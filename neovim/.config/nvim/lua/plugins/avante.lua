require("render-markdown").setup({
  file_types = { "markdown", "Avante", "markdown.Avante" },
})

-- Read the xAI key on every launch. The value stays in the environment
-- for this process and is not written into the config.
local function read_xai_key()
  local path = vim.fs.normalize("~/.xai")
  local file = io.open(path, "r")
  if not file then
    vim.notify("Avante: missing API key file " .. path, vim.log.levels.ERROR)
    return nil
  end
  local key = vim.trim(file:read("*a") or "")
  file:close()
  if key == "" then
    vim.notify("Avante: " .. path .. " is empty", vim.log.levels.ERROR)
    return nil
  end
  return key
end

local xai_key = read_xai_key()
if xai_key then
  vim.env.XAI_API_KEY = xai_key
end

-- Avante's sidebar uses NormalFloat, a lighter gray, and paints the cursor
-- line with Normal, which is near black. Use the editor colors instead.
-- These are set before setup so Avante keeps them.
local normal = vim.api.nvim_get_hl(0, { name = "Normal" })
local border = vim.api.nvim_get_hl(0, { name = "WinSeparator", link = false })
local bg, fg = normal.bg, normal.fg
vim.api.nvim_set_hl(0, "AvanteSidebarNormal", { fg = fg, bg = bg })
vim.api.nvim_set_hl(0, "AvanteSidebarWinSeparator", { fg = border.fg, bg = bg })
vim.api.nvim_set_hl(0, "AvanteSidebarWinHorizontalSeparator", { fg = bg, bg = bg })
vim.api.nvim_set_hl(0, "AvantePromptInput", { fg = fg, bg = bg })
vim.api.nvim_set_hl(0, "AvantePromptInputBorder", { fg = border.fg, bg = bg })
vim.api.nvim_set_hl(0, "AvanteReversedNormal", { fg = fg, bg = bg })
-- Header pills. The defaults are One Dark grays on the popup background.
vim.api.nvim_set_hl(0, "AvanteTitle", { fg = bg, bg = "#2ec27e", bold = true })
vim.api.nvim_set_hl(0, "AvanteReversedTitle", { fg = "#2ec27e", bg = bg })
vim.api.nvim_set_hl(0, "AvanteSubtitle", { fg = bg, bg = "#0ab9dc", bold = true })
vim.api.nvim_set_hl(0, "AvanteReversedSubtitle", { fg = "#0ab9dc", bg = bg })
vim.api.nvim_set_hl(0, "AvanteThirdTitle", { fg = fg, bg = "#3584e4", bold = true })
vim.api.nvim_set_hl(0, "AvanteReversedThirdTitle", { fg = "#3584e4", bg = bg })

require("avante").setup({
  provider = "xai",
  providers = {
    xai = {
      -- grok-code-fast-1, the plugin default, is not on the API.
      model = "grok-4.7",
    },
  },
  mappings = {
    -- <leader>aa opens chat. Ask keeps a key under the same prefix.
    ask = "<leader>aq",
  },
})
