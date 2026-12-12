vim.lsp.inline_completion.enable(true)

local options = { noremap = true, silent = true }

vim.keymap.set("n", "<leader>d", vim.lsp.buf.definition, options)
vim.keymap.set("n", "<leader>e", vim.lsp.buf.references, options)
vim.keymap.set("n", "<leader>n", vim.lsp.buf.rename, options)
vim.keymap.set("n", "<leader>t", vim.lsp.buf.type_definition, options)
vim.keymap.set("n", "<leader>y", vim.lsp.buf.implementation, options)
vim.keymap.set("n", "<leader>x", function()
  vim.diagnostic.jump({
    count = 1,
    on_jump = function()
      vim.diagnostic.open_float({ scope = "cursor", focus = false })
    end,
  })
end, options)
vim.keymap.set("n", "<leader>z", vim.diagnostic.setloclist, options)
vim.keymap.set('i', '<c-f>', vim.lsp.inline_completion.get, options)

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = {
        globals = { 'vim' },
      },
    },
  },
})

vim.lsp.config('rust_analyzer', {
  settings = {
    ['rust-analyzer'] = {
      cargo = { allFeatures = true },
    },
  },
})

vim.lsp.enable({
  "astro",
  "buf_ls",
  "cairo_ls",
  "clangd",
  "copilot",
  "docker_language_server",
  "efm",
  "gopls",
  "hls",
  "lua_ls",
  "mdx_analyzer",
  "metals",
  "move_analyzer",
  "oxfmt",
  "oxlint",
  "pylsp",
  "pyrefly",
  "rubocop",
  "ruff",
  "rust_analyzer",
  -- spell-checker: disable-next-line
  "solidity_ls_nomicfoundation",
  "sqruff",
  -- spell-checker: disable-next-line
  "terraformls",
  "tombi",
  "tsc",
})

local group = vim.api.nvim_create_augroup("InitLsp", {})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  callback = function()
    vim.lsp.buf.format({
      filter = function(client)
        return client.name ~= "tsc"
      end
    })
  end,
})

vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
  group = group,
  callback = function()
    vim.diagnostic.open_float(nil, { focus = false })
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)

    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, event.buf)
    end
  end,
})
