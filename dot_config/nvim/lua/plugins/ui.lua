return {
  {
    "EdenEast/nightfox.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("nightfox")
    end,
  },
  { "nvim-tree/nvim-web-devicons", lazy = true },
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {},
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    keys = {
      { "<Leader>w", "<Cmd>WhichKey<CR>", desc = "Show keymaps" },
    },
    opts = {
      spec = {
        { "<Leader>c", group = "code" },
        { "<Leader>g", group = "git" },
        { "<Leader>t", group = "telescope" },
      },
    },
  },
}
