-- https://docs.astral.sh/ruff/editors/setup/#neovim
-- Use Ruff's native server for linting, formatting, and import organization.
---@type vim.lsp.Config
return {
  cmd = { 'ruff', 'server' },
  filetypes = { 'python' },
  root_markers = { 'pyproject.toml', 'ruff.toml', '.ruff.toml', '.git' },
  on_attach = function(client, bufnr)
    -- Let ty provide Python hover information.
    client.server_capabilities.hoverProvider = false

    local function source_action(kind)
      vim.lsp.buf.code_action({
        context = { only = { kind }, diagnostics = {} },
        apply = true,
      })
    end

    vim.api.nvim_buf_create_user_command(bufnr, 'LspRuffOrganizeImports', function()
      source_action('source.organizeImports.ruff')
    end, { desc = 'Organize imports with Ruff' })

    vim.api.nvim_buf_create_user_command(bufnr, 'LspRuffFixAll', function()
      source_action('source.fixAll.ruff')
    end, { desc = 'Apply all available Ruff fixes (safe by default)' })
  end,
}
