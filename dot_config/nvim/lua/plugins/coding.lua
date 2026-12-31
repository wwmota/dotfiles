local parsers = {
  "bash",
  "css",
  "dockerfile",
  "html",
  "javascript",
  "json",
  "make",
  "python",
  "sql",
  "toml",
  "tsx",
  "typescript",
  "yaml",
}

return {
  {
    -- パーサーのビルドに tree-sitter CLI (`make mise-tools`) と
    -- Cコンパイラ (`make apt-install`) が必要
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      -- 旧masterブランチから更新する途中では install がない
      if ts.install then
        local missing = vim.tbl_filter(function(cmd)
          return vim.fn.executable(cmd) == 0
        end, { "tree-sitter", "cc" })
        if #missing == 0 then
          ts.install(parsers)
        else
          vim.notify("Treesitter parsers not installed: missing " .. table.concat(missing, ", "), vim.log.levels.WARN)
        end
      end
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter_start", {}),
        callback = function(args)
          -- パーサーがない言語では通常のシンタックスハイライトのままにする
          pcall(vim.treesitter.start, args.buf)
        end,
      })
    end,
  },
  {
    -- コメントの切り替え自体はNeovim標準の gc / gcc。JSXなど混在言語の記号を補う
    "folke/ts-comments.nvim",
    event = "VeryLazy",
    opts = {},
  },
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {},
  },
  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
  },
  {
    "kylechui/nvim-surround",
    version = "*",
    event = "VeryLazy",
    opts = {},
  },
  {
    "saghen/blink.cmp",
    version = "1.*",
    dependencies = { "rafamadriz/friendly-snippets" },
    event = { "InsertEnter", "CmdlineEnter" },
    opts = {
      keymap = {
        preset = "enter",
        ["<C-l>"] = { "show", "fallback" },
      },
      completion = {
        documentation = { auto_show = true },
        ghost_text = { enabled = true },
      },
    },
  },
}
