-- Highlighting comes from Neovim. This plugin installs the parsers and queries.
-- Filetype yaml.ansible uses the yaml parser: get_lang() keeps the part before the dot.

-- These filetypes do not share a name with their parser.
vim.treesitter.language.register("bash", "sh")
vim.treesitter.language.register("latex", "tex")

local languages = {
  "asm", -- assembly
  "bash", -- bash and sh
  "c",
  "cmake",
  "comment", -- injected into comments
  "cpp",
  "diff",
  "dockerfile",
  "doxygen", -- injected into C and C++ doc comments
  "html", -- injected into markdown
  "html_tags",
  "latex",
  "lua",
  "luadoc", -- injected into Lua doc comments
  "luap", -- injected into Lua patterns
  "make",
  "markdown",
  "markdown_inline", -- inline markdown highlighting
  "nasm",
  "nginx",
  "perl",
  "pod", -- injected into Perl documentation
  "printf", -- injected into format strings
  "python",
  "query",
  "regex", -- injected into regular expressions
  "rust",
  "vim",
  "vimdoc",
  "yaml", -- yaml and ansible
}

require("nvim-treesitter").install(languages):wait(300000)

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("treesitter_highlight", { clear = true }),
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
    if lang and vim.treesitter.language.add(lang) then
      vim.treesitter.start(args.buf, lang)
    end
  end,
})
