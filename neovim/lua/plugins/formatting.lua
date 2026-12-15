-- lua/plugins/formatting.lua
-- Auto-formatter configuration.
--   C/C++  -> clang-format (via clangd LSP)
--   Rust   -> rustfmt      (via rust-analyzer LSP)
-- A .clang-format / rustfmt.toml in your project root controls style.
-------------------------------------------------------- Toggle state
local fmt_enabled = true
-------------------------------------------------------- Minimal-diff apply
-- Replace a buffer's contents with `new_lines`, touching only the lines that
-- actually changed.
--
-- A wholesale nvim_buf_set_lines(0, -1) deletes every line in the buffer, and
-- that invalidates the extmarks vim.diagnostic uses to track where each error
-- lives: LSP diagnostics stop rendering (or get re-placed at stale positions)
-- until the server happens to republish, which it won't if the reformat was a
-- no-op. Diffing and editing only the changed hunks leaves untouched lines --
-- and the marks anchored to them -- alone.
--
-- Returns true if anything was changed.
local function apply_lines(bufnr, new_lines)
  local old_lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local hunks = vim.diff(
    table.concat(old_lines, "\n") .. "\n",
    table.concat(new_lines, "\n") .. "\n",
    { result_type = "indices" }
  )
  if not hunks or #hunks == 0 then return false end

  -- Back to front, so the indices of earlier hunks stay valid as we edit.
  for i = #hunks, 1, -1 do
    local start_a, count_a, start_b, count_b = unpack(hunks[i])
    -- count_a == 0 is a pure insertion *after* line start_a; otherwise
    -- start_a is the first replaced line (1-indexed -> 0-indexed).
    local first = count_a == 0 and start_a or start_a - 1
    local replacement = {}
    for j = start_b, start_b + count_b - 1 do
      replacement[#replacement + 1] = new_lines[j]
    end
    vim.api.nvim_buf_set_lines(bufnr, first, first + count_a, false, replacement)
  end
  return true
end

-- Split formatter stdout into buffer lines, dropping only the trailing newline
-- the formatter emits. (vim.split's trimempty would also eat blank lines at the
-- top of the file, which clang-format deliberately preserves -- that showed up
-- as a spurious delete hunk on every save.)
local function to_lines(s)
  local lines = vim.split(s, "\n")
  if lines[#lines] == "" then table.remove(lines) end
  return lines
end
-------------------------------------------------------- Format on save (C/C++)
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = { "*.c", "*.cpp", "*.h", "*.hpp" },
  callback = function(args)
    if not fmt_enabled then return end

    -- Shell out to clang-format directly (bypasses clangd root_dir/attach
    -- issues, and uses the clang-format on PATH rather than the much older
    -- one embedded in Apple's clangd) but feed it the in-memory buffer via
    -- stdin/stdout instead of rewriting the file on disk: BufWritePre fires
    -- before Neovim writes the buffer, so an -i edit on disk formats stale
    -- content and :edit! would blow away unsaved changes.
    local bufnr = args.buf
    local file = vim.api.nvim_buf_get_name(bufnr)
    if file == "" then return end

    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
    -- vim.system keeps stderr out of stdout; vim.fn.system merges the two, so
    -- any warning clang-format printed used to land in the buffer as code.
    local proc = vim.system(
      { "clang-format", "--style=file", "--assume-filename=" .. file },
      { stdin = table.concat(lines, "\n") .. "\n", text = true }
    ):wait()

    if proc.code ~= 0 then
      vim.notify("clang-format failed:\n" .. (proc.stderr or ""), vim.log.levels.WARN)
      return
    end

    local view = vim.fn.winsaveview()
    if apply_lines(bufnr, to_lines(proc.stdout)) then
      vim.fn.winrestview(view)
    end
  end,
  desc = "clang-format on save (C/C++, direct binary call)",
})

-------------------------------------------------------- Format on save (Rust)
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = { "*.rs" },
  callback = function()
    if not fmt_enabled then return end
    vim.lsp.buf.format({
      filter = function(client)
        return client.name == "rust_analyzer"
      end,
      timeout_ms = 2000,
      async = false,
    })
  end,
  desc = "rustfmt on save (Rust)",
})
--------------------------------------------------------
-- Format on save (Zig)
--------------------------------------------------------
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = { "*.zig", "*.zon" },
  callback = function()
    if not fmt_enabled then return end
    vim.lsp.buf.format({
      filter = function(client)
        return client.name == "zls"
      end,
      timeout_ms = 2000,
    })
  end,
  desc = "zig fmt on save (Zig)",
})
--------------------------------------------------------
-- Format on save (SQL / DuckDB)
--------------------------------------------------------
-- No reliable LSP formatter exists for SQL (sqls is unmaintained,
-- sqlls is flaky), so shell out to `sql-formatter` instead.
--   npm install -g sql-formatter
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = { "*.sql" },
  callback = function(args)
    if not fmt_enabled then return end
    local bufnr = args.buf
    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
    local proc = vim.system(
      { "sql-formatter", "--language", "duckdb" },
      { stdin = table.concat(lines, "\n") .. "\n", text = true }
    ):wait()

    if proc.code ~= 0 then
      vim.notify("sql-formatter failed:\n" .. (proc.stderr or ""), vim.log.levels.WARN)
      return
    end

    local view = vim.fn.winsaveview()
    if apply_lines(bufnr, to_lines(proc.stdout)) then
      vim.fn.winrestview(view)
    end
  end,
  desc = "sql-formatter on save (SQL/DuckDB)",
})
-------------------------------------------------------- :FormatToggle
vim.api.nvim_create_user_command("FormatToggle", function()
  fmt_enabled = not fmt_enabled
  local state = fmt_enabled and "ENABLED" or "DISABLED"
  local level = fmt_enabled and vim.log.levels.INFO or vim.log.levels.WARN
  vim.notify("Auto-format on save: " .. state, level)
end, { desc = "Toggle format on save" })
