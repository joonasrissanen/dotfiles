return {
  "rachartier/tiny-cmdline.nvim",
  lazy = false,
  init = function()
    vim.o.cmdheight = 0
    vim.o.showcmdloc = "statusline"
  end,
  config = function()
    require("tiny-cmdline").setup {
      native_types = {},
      on_reposition = require("tiny-cmdline").adapters.blink,
    }
  end,
}
