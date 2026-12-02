local handlers = require "core.handlers"

local servers = {}
for _, file in ipairs(vim.fn.readdir(vim.fn.stdpath "config" .. "/lsp")) do
  local name = file:match "^(.*)%.lua$"
  if name then
    table.insert(servers, name)
  end
end

vim.hl.priorities.semantic_tokens = 95 -- Or any number lower than 100, treesitter's priority level

local function on_jump(diagnostic, bufnr)
  if diagnostic then
    vim.diagnostic.open_float { bufnr = bufnr, scope = "cursor", focus = false }
  end
end

-- Appearance of diagnostics
vim.diagnostic.config {
  virtual_text = {
    prefix = "●",
    -- Add a custom format function to show error codes
    format = function(diagnostic)
      local code = diagnostic.code and string.format("[%s]", diagnostic.code) or ""
      return string.format("%s %s", code, diagnostic.message)
    end,
  },
  underline = true,
  update_in_insert = true,
  float = {
    source = true, -- Or "if_many"
  },
  jump = { on_jump = on_jump },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.INFO] = " ",
      [vim.diagnostic.severity.HINT] = "󰌵 ",
    },
  },
}

vim.lsp.config("*", {
  capabilities = handlers.capabilities,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("Lsp", { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client then
      handlers.on_attach(client, args.buf)
    end
  end,
})

vim.lsp.enable(servers)
