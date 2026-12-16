-- Built-in client (vim.lsp). nvim-lspconfig provides the server configs.
-- Mason installs the binaries. mason-lspconfig enables them with vim.lsp.enable().

-- Recognize the Neovim API while editing this config.
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = {
        checkThirdParty = false,
        library = { vim.env.VIMRUNTIME },
      },
    },
  },
})

require("mason").setup()

-- CloudFormation short tags. Without these, yamlls flags !Ref and friends.
local cloudformation_tags = {
  "!And",
  "!And sequence",
  "!If",
  "!If sequence",
  "!Not",
  "!Not sequence",
  "!Equals",
  "!Equals sequence",
  "!Or",
  "!Or sequence",
  "!FindInMap",
  "!FindInMap sequence",
  "!Base64",
  "!Base64 scalar",
  "!Cidr",
  "!Cidr sequence",
  "!Ref",
  "!Ref scalar",
  "!Sub",
  "!Sub scalar",
  "!Sub sequence",
  "!GetAtt",
  "!GetAtt scalar",
  "!GetAtt sequence",
  "!GetAZs",
  "!GetAZs scalar",
  "!ImportValue",
  "!ImportValue scalar",
  "!Join",
  "!Join sequence",
  "!Select",
  "!Select sequence",
  "!Split",
  "!Split sequence",
  "!Condition",
  "!Condition scalar",
  "!Transform",
  "!Transform mapping",
  "!ForEach",
  "!ForEach sequence",
  "!Length",
  "!Length scalar",
  "!Length sequence",
  "!ToJsonString",
  "!ToJsonString scalar",
  "!ToJsonString sequence",
  "!ToJsonString mapping",
}

local python = vim.fn.executable("python") == 1 and "python" or "python3"

-- yaml.ansible only. yamlls stays on filetype yaml, so the two never attach together.
vim.lsp.config("ansiblels", {
  filetypes = { "yaml.ansible" },
  root_markers = { "ansible.cfg", ".ansible-lint", ".git" },
  settings = {
    ansible = {
      python = { interpreterPath = python },
      validation = {
        lint = { enabled = vim.fn.executable("ansible-lint") == 1 },
      },
    },
  },
})

vim.lsp.config("yamlls", {
  filetypes = { "yaml", "yaml.docker-compose", "yaml.gitlab", "yaml.helm-values" },
  settings = {
    yaml = {
      customTags = cloudformation_tags,
      schemaStore = { enable = true },
      format = { enable = true },
    },
  },
})

-- asm-lsp also understands NASM buffers. Neovim sometimes sets that filetype.
vim.lsp.config("asm_lsp", {
  filetypes = { "asm", "vmasm", "nasm" },
})

-- Types, completions, and navigation. Ruff owns unused imports and import order.
vim.lsp.config("basedpyright", {
  settings = {
    basedpyright = {
      disableOrganizeImports = true,
      analysis = {
        diagnosticSeverityOverrides = {
          reportUnusedImport = "none",
        },
      },
    },
  },
})

-- cmake-language-server currently crashes on the pygls Mason installs.
-- neocmakelsp is the maintained server. Snippet support lets it return completions.
vim.lsp.config("neocmake", {
  capabilities = {
    textDocument = {
      completion = {
        completionItem = { snippetSupport = true },
      },
    },
  },
})

-- Built-in completion. Trigger characters such as "." open it, and accepting
-- an item applies snippets and extra edits such as added imports.
vim.api.nvim_create_autocmd("LspAttach", {
  desc = "Enable LSP completion",
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client then
      return
    end
    -- Type hover stays with basedpyright. Ruff's hover is the lint rule text.
    if client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
    end
  end,
})

require("mason-lspconfig").setup({
  ensure_installed = {
    "clangd", -- C and C++
    "autotools_ls", -- Makefile
    "texlab", -- LaTeX
    "basedpyright", -- Python types
    "ruff", -- Python lint, format, and unused-import fixes
    "rust_analyzer", -- Rust
    "lua_ls", -- Lua
    "bashls", -- Bash
    "ansiblels", -- Ansible (filetype yaml.ansible)
    "asm_lsp", -- Assembly
    "neocmake", -- CMake
    "dockerls", -- Dockerfile
    "marksman", -- Markdown
    "nginx_language_server", -- nginx
    "perlnavigator", -- Perl
    "yamlls", -- YAML, including CloudFormation
  },
})
