-- ]c and [c stay on git hunks. Class jumps use k instead.
require("nvim-treesitter-textobjects").setup({
  select = {
    lookahead = true,
    selection_modes = {
      ["@function.outer"] = "V",
      ["@function.inner"] = "V",
      ["@class.outer"] = "V",
      ["@class.inner"] = "V",
      ["@parameter.outer"] = "v",
    },
  },
  move = {
    set_jumps = true,
  },
})

local select = require("nvim-treesitter-textobjects.select")
local move = require("nvim-treesitter-textobjects.move")

local function select_map(lhs, query, desc)
  vim.keymap.set({ "x", "o" }, lhs, function()
    select.select_textobject(query, "textobjects")
  end, { desc = desc, silent = true })
end

local function move_map(lhs, method, query, desc)
  vim.keymap.set({ "n", "x", "o" }, lhs, function()
    move[method](query, "textobjects")
  end, { desc = desc, silent = true })
end

select_map("af", "@function.outer", "A function")
select_map("if", "@function.inner", "Inner function")
select_map("ac", "@class.outer", "A class")
select_map("ic", "@class.inner", "Inner class")
select_map("aa", "@parameter.outer", "An argument")
select_map("ia", "@parameter.inner", "Inner argument")

move_map("]f", "goto_next_start", "@function.outer", "Next function")
move_map("[f", "goto_previous_start", "@function.outer", "Previous function")
move_map("]F", "goto_next_end", "@function.outer", "Next function end")
move_map("[F", "goto_previous_end", "@function.outer", "Previous function end")
move_map("]a", "goto_next_start", "@parameter.inner", "Next argument")
move_map("[a", "goto_previous_start", "@parameter.inner", "Previous argument")
move_map("]A", "goto_next_end", "@parameter.inner", "Next argument end")
move_map("[A", "goto_previous_end", "@parameter.inner", "Previous argument end")
move_map("]k", "goto_next_start", "@class.outer", "Next class")
move_map("[k", "goto_previous_start", "@class.outer", "Previous class")
move_map("]K", "goto_next_end", "@class.outer", "Next class end")
move_map("[K", "goto_previous_end", "@class.outer", "Previous class end")
