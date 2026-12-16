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
