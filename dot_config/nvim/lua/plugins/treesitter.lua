local ensure_installed = {
  "vim",
  "vimdoc",
  "lua",
  "html",
  "css",
  "javascript",
  "typescript",
  "tsx",
  "c",
  "markdown",
  "markdown_inline",
  "python",
  "terraform",
  "hcl",
  "go",
  "gomod",
  "gosum",
  "bash",
  "json",
  "yaml",
  "toml",
  "dockerfile",
  "cue",
  "sql",
  "rust",
  "templ",
  "gitcommit",
  "git_config",
  "git_rebase",
  "gitignore",
  "make",
  "xml",
  "pkl",
}

return {
  {
    "apple/pkl-neovim",
    lazy = false,
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    build = function()
      require("pkl-neovim").init()
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require "nvim-treesitter"
      ts.setup {}
      ts.install(ensure_installed)

      vim.treesitter.language.register("javascript", "blobl")

      local max_filesize = 100 * 1024
      local available

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("joonasrissanen/treesitter", { clear = true }),
        callback = function(args)
          local buf = args.buf
          local lang = vim.treesitter.language.get_lang(args.match)
          if not lang or lang == "html" then
            return
          end

          local stats = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
          if stats and stats.size > max_filesize then
            vim.notify(
              "File larger than 100KB treesitter disabled for performance",
              vim.log.levels.WARN,
              { title = "Treesitter" }
            )
            return
          end

          local function start()
            if not vim.api.nvim_buf_is_valid(buf) then
              return
            end
            if not pcall(vim.treesitter.start, buf, lang) then
              return
            end
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            vim.wo[0][0].foldmethod = "expr"
            vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
            if lang == "markdown" then
              vim.bo[buf].syntax = "on"
            end
          end

          if vim.tbl_contains(ts.get_installed(), lang) then
            start()
            return
          end

          available = available or ts.get_available()
          if vim.tbl_contains(available, lang) then
            ts.install({ lang }):await(function()
              vim.schedule(start)
            end)
          end
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("treesitter-context").setup {
        enable = true,
        multiwindow = false,
        max_lines = 0,
        min_window_height = 0,
        line_numbers = true,
        multiline_threshold = 20,
        trim_scope = "outer",
        mode = "cursor",
        separator = nil,
        zindex = 20,
        on_attach = nil,
      }
    end,
  },
}
