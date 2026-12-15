local M = {}

-------------------------------------------------------------------------------
-- Configurable paths
-------------------------------------------------------------------------------

--- Defaults; override any of these by passing a table to M.setup(opts).
--- Each path is independent; point it wherever that file lives on your machine.
M.config = {
  -- jdtls launcher script
  jdtls_bin = vim.fn.expand('~/.vscode-server/extensions/redhat.java-1.56.0-linux-x64/server/bin/jdtls'),

  -- OPTIONAL: java-debug plugin jar (glob). Set to false to disable debugging.
  java_debug_glob = '~/.vscode-server/extensions/vscjava.vscode-java-debug-0.59.0/server/com.microsoft.java.debug.plugin-*.jar',

  -- OPTIONAL: java-test plugin jar (glob). Set to false to disable test running.
  java_test_glob = '~/.vscode-server/extensions/vscjava.vscode-java-test-0.46.0/server/com.microsoft.java.test.plugin-*.jar',

  -- OPTIONAL: Lombok jar, passed as a javaagent so jdtls understands Lombok
  -- annotations. Set to false to disable.
  lombok_jar = vim.fn.expand('~/.local/share/java/lombok.jar'),

  -- Log file for this module
  log_path = vim.fn.stdpath('log') .. '/jdtls.log',

  -- Parent directory for per-project jdtls workspaces
  workspace_root = vim.fn.stdpath('cache') .. '/jdtls-workspace',

  -- Files/dirs that mark the root of a project
  root_markers = { 'settings.gradle', 'settings.gradle.kts', 'pom.xml', '.git' },
}

-------------------------------------------------------------------------------

--- Append a timestamped message to the jdtls log file.
--- @param msg string
local function log(msg)
  local f = io.open(M.config.log_path, 'a')
  if f then
    f:write(os.date('%Y-%m-%d %H:%M:%S') .. ' ' .. msg .. '\n')
    f:close()
  end
end

--- Find the jar matching an optional glob.
--- Returns nil if the glob is disabled (false/nil/'') or matches nothing.
--- @param name string label used in log/notify messages
--- @param pattern string|false|nil
--- @return string|nil
local function find_jar(name, pattern)
  if not pattern or pattern == '' then
    log(name .. ': disabled')
    return nil
  end

  local matches = vim.split(vim.fn.glob(pattern), '\n', { trimempty = true })
  log(name .. '=' .. vim.inspect(matches))

  if #matches == 0 then
    log(name .. ': no jar matched ' .. pattern .. ', skipping')
    return nil
  end
  if #matches > 1 then
    vim.notify('jdtls: ' .. name .. ' matched ' .. #matches .. ' jars, using the first', vim.log.levels.WARN)
  end
  return matches[1]
end

--- Return the path if the optional file is configured and exists, else nil.
--- @param name string label used in log messages
--- @param path string|false|nil
--- @return string|nil
local function optional_file(name, path)
  if not path or path == '' then
    log(name .. ': disabled')
    return nil
  end
  if vim.fn.filereadable(path) == 0 then
    log(name .. ': not found at ' .. path .. ', skipping')
    return nil
  end
  return path
end

-- Which optional features were found; read by on_attach.
local features = { debug = false, test = false }

--- Resolve plugin jars for java-debug and java-test.
--- @return string[] list of absolute jar paths to pass as jdtls bundles
local function find_bundles()
  local bundles = {}

  local debug_jar = find_jar('java_debug', M.config.java_debug_glob)
  if debug_jar then
    table.insert(bundles, debug_jar)
  end

  local test_jar = find_jar('java_test', M.config.java_test_glob)
  if test_jar then
    table.insert(bundles, test_jar)
  end

  features.debug = debug_jar ~= nil
  features.test = test_jar ~= nil

  return bundles
end

--- Called by jdtls when it attaches to a buffer. Sets up DAP and keymaps.
--- @param _client vim.lsp.Client
--- @param bufnr integer
local function on_attach(_client, bufnr)
  local jdtls = require('jdtls')

  -- DAP needs the java-debug bundle
  if features.debug then
    jdtls.setup_dap({ hotcodereplace = 'auto' })
    if jdtls.setup_dap_main_class_configs then
      jdtls.setup_dap_main_class_configs()
    end
  end

  local opts = { noremap = true, silent = true, buffer = bufnr }

  -- Navigation
  vim.keymap.set('n', 'gd',  vim.lsp.buf.definition,      opts)
  vim.keymap.set('n', 'gD',  vim.lsp.buf.declaration,     opts)
  vim.keymap.set('n', 'gi',  vim.lsp.buf.implementation,  opts)
  vim.keymap.set('n', 'gr',  vim.lsp.buf.references,      opts)
  vim.keymap.set('n', 'gt',  vim.lsp.buf.type_definition, opts)

  -- Info
  vim.keymap.set('n', 'K',          vim.lsp.buf.hover,          opts)
  vim.keymap.set('i', '<C-k>',      vim.lsp.buf.signature_help, opts)

  -- Actions
  vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename,        opts)
  vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action,   opts)
  vim.keymap.set('v', '<leader>ca', vim.lsp.buf.code_action,   opts)
  vim.keymap.set('n', '<leader>q',  vim.diagnostic.setloclist, opts)
  vim.keymap.set('n', 'F', function() vim.lsp.buf.format({ async = true }) end, opts)
  vim.keymap.set('v', 'F', function() vim.lsp.buf.format({ async = true }) end, opts)

  -- jdtls refactors
  vim.keymap.set('n', '<leader>jo', jdtls.organize_imports,                    opts)
  vim.keymap.set('n', '<leader>jv', jdtls.extract_variable,                    opts)
  vim.keymap.set('v', '<leader>jv', function() jdtls.extract_variable(true) end, opts)
  vim.keymap.set('n', '<leader>jc', jdtls.extract_constant,                    opts)
  vim.keymap.set('n', '<leader>jm', jdtls.extract_method,                      opts)
  vim.keymap.set('v', '<leader>jm', function() jdtls.extract_method(true) end,   opts)

  -- Test running needs both the java-test and java-debug bundles
  if features.test and features.debug then
    vim.keymap.set('n', '<leader>jt', jdtls.test_nearest_method, opts)
    vim.keymap.set('n', '<leader>jT', jdtls.test_class,          opts)
    vim.keymap.set('n', '<leader>jd', jdtls.test_nearest_method, opts)
  end
end

--- Start or attach jdtls for the current buffer. Called from ftplugin/java.lua.
--- @param opts? table overrides for M.config
function M.setup(opts)
  if opts then
    M.config = vim.tbl_deep_extend('force', M.config, opts)
  end
  local cfg = M.config

  local jdtls = require('jdtls')

  -- get bundles for jdtls
  local bundles = find_bundles()

  -- indicates the root of the project
  local root_dir = vim.fs.root(0, cfg.root_markers)
  log(' root_dir=' .. vim.inspect(root_dir))
  if not root_dir then
    log('WARN: no project root found')
    return
  end

  -- name of the project
  local project_name = vim.fn.fnamemodify(root_dir, ':t')
  local workspace = cfg.workspace_root .. '/' .. project_name
  log(' workspace=' .. workspace)

  -- add cmp
  local cmp_caps = require('cmp_nvim_lsp').default_capabilities()

  -- build the command; lombok is only added if configured and present
  local cmd = { cfg.jdtls_bin }
  local lombok_jar = optional_file('lombok_jar', cfg.lombok_jar)
  if lombok_jar then
    table.insert(cmd, '--jvm-arg=-javaagent:' .. lombok_jar)
  end
  vim.list_extend(cmd, { '-data', workspace })

  local config = {
    cmd = cmd,
    root_dir = root_dir,
    settings = {
      java = {
        format = { enabled = true },
        saveActions = { organizeImports = true },
        completion = {
          favoriteStaticMembers = {
            'org.junit.Assert.*',
            'org.junit.jupiter.api.Assertions.*',
            'org.mockito.Mockito.*',
          },
        },
      },
    },
    capabilities = cmp_caps,
    init_options = {
      bundles = bundles,
    },
    on_attach = on_attach,
  }

  jdtls.start_or_attach(config)
end

return M
