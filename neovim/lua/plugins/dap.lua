local ok_dap, dap = pcall(require, 'dap')
local ok_ui,  dapui = pcall(require, 'dapui')

if not (ok_dap and ok_ui) then return end

dapui.setup()

dap.listeners.after.event_initialized['dapui_config'] = function() dapui.open() end
dap.listeners.before.event_terminated['dapui_config'] = function() dapui.close() end
dap.listeners.before.event_exited['dapui_config']     = function() dapui.close() end

local opts = { noremap = true, silent = true }

vim.keymap.set('n', '<leader>dc', dap.continue,          opts)
vim.keymap.set('n', '<leader>do', dap.step_over,         opts)
vim.keymap.set('n', '<leader>di', dap.step_into,         opts)
vim.keymap.set('n', '<leader>dO', dap.step_out,          opts)
vim.keymap.set('n', '<leader>db', dap.toggle_breakpoint, opts)
vim.keymap.set('n', '<leader>dB', function()
  dap.set_breakpoint(vim.fn.input('Breakpoint condition: '))
end, opts)
vim.keymap.set('n', '<leader>dr', dap.repl.open,         opts)
vim.keymap.set('n', '<leader>dl', dap.run_last,          opts)
vim.keymap.set('n', '<leader>du', dapui.toggle,          opts)
vim.keymap.set('n', '<leader>de', dapui.eval,            opts)
vim.keymap.set('v', '<leader>de', dapui.eval,            opts)
