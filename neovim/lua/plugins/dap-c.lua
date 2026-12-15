local ok, dap = pcall(require, 'dap')
if not ok then return end

dap.adapters.gdb = {
  type = 'executable',
  command = 'gdb',
  args = { '--interpreter=dap', '--eval-command', 'set print pretty on' },
}

dap.adapters.lldb = {
  type = 'executable',
  command = '/Library/Developer/CommandLineTools/usr/bin/lldb-dap',
  name = 'lldb'
}


local last_binary = nil

local function pick_binary()
  last_binary = vim.fn.input('Binary: ', last_binary or (vim.fn.getcwd() .. '/'), 'file')
  return last_binary
end

local config = {
  {
    name = 'Launch',
    type = 'lldb',
    request = 'launch',
    program = function()
      return last_binary or pick_binary()
    end,
    cwd = '${workspaceFolder}',
    stopAtBeginningOfMainSubprogram = false,
  },
  {
    name = 'Launch (pick binary)',
    type = 'lldb',
    request = 'launch',
    program = pick_binary,
    cwd = '${workspaceFolder}',
    stopAtBeginningOfMainSubprogram = false,
  },
  {
    name = 'Attach',
    type = 'lldb',
    request = 'attach',
    pid = require('dap.utils').pick_process,
    cwd = '${workspaceFolder}',
  },
}

dap.configurations.c   = config
dap.configurations.cpp = config
