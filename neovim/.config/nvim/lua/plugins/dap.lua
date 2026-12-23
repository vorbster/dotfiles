-- Debugger UI, inline values, and Mason-installed adapters.
-- Python uses debugpy. C, C++, and Rust use CodeLLDB.
-- Breakpoint signs share the one sign column with git and outrank it.

local signs = {
  DapBreakpoint = { text = "●", texthl = "DiagnosticError" },
  DapBreakpointCondition = { text = "◆", texthl = "DiagnosticWarn" },
  DapBreakpointRejected = { text = "○", texthl = "DiagnosticError" },
  DapLogPoint = { text = "◆", texthl = "DiagnosticInfo" },
  DapStopped = { text = "→", texthl = "DiagnosticOk" },
}
for name, spec in pairs(signs) do
  vim.fn.sign_define(name, spec)
end

local dap = require("dap")
local dapui = require("dapui")

-- The interpreter is chosen when a session starts, from the file's venv.
local python_path = require("config.python")

require("mason-nvim-dap").setup({
  ensure_installed = { "python", "codelldb" },
  handlers = {
    python = function(config)
      for _, configuration in ipairs(config.configurations) do
        configuration.pythonPath = python_path
      end
      require("mason-nvim-dap").default_setup(config)
    end,
  },
})

dapui.setup()
require("nvim-dap-virtual-text").setup()

dap.listeners.before.attach.dapui_config = function()
  dapui.open()
end
dap.listeners.before.launch.dapui_config = function()
  dapui.open()
end
dap.listeners.before.event_terminated.dapui_config = function()
  dapui.close()
end
dap.listeners.before.event_exited.dapui_config = function()
  dapui.close()
end

local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { desc = desc, silent = true })
end

map("n", "<leader>dc", dap.continue, "Continue")
map("n", "<leader>db", dap.toggle_breakpoint, "Toggle breakpoint")
map("n", "<leader>dB", function()
  dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, "Conditional breakpoint")
map("n", "<leader>do", dap.step_over, "Step over")
map("n", "<leader>di", dap.step_into, "Step into")
map("n", "<leader>dO", dap.step_out, "Step out")
map("n", "<leader>dC", dap.run_to_cursor, "Run to cursor")
map("n", "<leader>dt", dap.terminate, "Terminate")
map("n", "<leader>dl", dap.run_last, "Run last")
map("n", "<leader>du", dapui.toggle, "Toggle debugger UI")
map({ "n", "v" }, "<leader>de", function()
  dapui.eval()
end, "Evaluate")
