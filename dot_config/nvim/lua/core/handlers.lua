local M = {}
local map = vim.keymap.set

vim.api.nvim_create_user_command("LspLogs", function()
  vim.cmd("edit " .. vim.lsp.log.get_filename())
end, { nargs = 0, desc = "Show LSP logs" })

M.on_attach = function(client, bufnr)
  local function opts(desc)
    return { buf = bufnr, desc = "LSP " .. desc }
  end

  map("n", "gD", vim.lsp.buf.declaration, opts "Go to declaration")
  map("n", "gd", vim.lsp.buf.definition, opts "Go to definition")
  map("n", "<leader>wa", vim.lsp.buf.add_workspace_folder, opts "Add workspace folder")
  map("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, opts "Remove workspace folder")

  map("n", "<leader>wl", function()
    print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
  end, opts "List workspace folders")

  map("n", "<leader>D", vim.lsp.buf.type_definition, opts "Go to type definition")
  map("n", "<leader>ra", vim.lsp.buf.rename, opts "Rename")

  if client:supports_method("textDocument/inlineCompletion", bufnr) then
    vim.lsp.inline_completion.enable(true, { bufnr = bufnr })
    map("i", "<C-f>", vim.lsp.inline_completion.get, opts "Accept inline completion")
    map("i", "<C-g>", vim.lsp.inline_completion.select, opts "Switch inline completion")
  end
end

M.capabilities = vim.lsp.protocol.make_client_capabilities()

return M
