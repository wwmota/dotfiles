return {
  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    cmd = "Mason",
    keys = {
      { "<Leader>m", "<Cmd>Mason<CR>", desc = "Mason" },
    },
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "neovim/nvim-lspconfig",
      "saghen/blink.cmp",
    },
    config = function()
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            workspace = {
              checkThirdParty = false,
              library = { vim.env.VIMRUNTIME },
            },
          },
        },
      })

      -- bashlsは起動時にPATH内の全コマンドを走査する。WSLでは /mnt/c が遅く
      -- 起動に30秒近くかかるため、Windows側のディレクトリを除く
      local path = vim.tbl_filter(function(dir)
        return not vim.startswith(dir, "/mnt/")
      end, vim.split(vim.env.PATH, ":"))
      vim.lsp.config("bashls", { cmd_env = { PATH = table.concat(path, ":") } })

      -- 標準のキー (K, grn: rename, gra: code action, grr: references) に追加する分
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lsp_keymaps", {}),
        callback = function(args)
          local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
          end
          map("gd", "<Cmd>Telescope lsp_definitions<CR>", "Go to definition")
          map("gh", "<Cmd>Telescope lsp_references<CR>", "References")
          map("<Leader>ca", vim.lsp.buf.code_action, "Code action")
        end,
      })

      -- インストール済みのサーバーは自動で有効になる
      require("mason-lspconfig").setup({
        ensure_installed = {
          "bashls",
          "dockerls",
          "jsonls",
          "lua_ls",
          "pyright",
          "ts_ls",
        },
      })
    end,
  },
}
