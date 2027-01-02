return {
  {
    "nvim-telescope/telescope.nvim",
    version = "*",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope-file-browser.nvim",
    },
    cmd = "Telescope",
    keys = {
      { "<C-e>", "<Cmd>Telescope file_browser<CR>", desc = "File browser" },
      { "<C-p>", "<Cmd>Telescope oldfiles<CR>", desc = "Recent files" },
      { "<Leader>tf", "<Cmd>Telescope find_files<CR>", desc = "Find files" },
      { "<Leader>tl", "<Cmd>Telescope live_grep<CR>", desc = "Live grep" },
      { "<Leader>tb", "<Cmd>Telescope buffers<CR>", desc = "Buffers" },
      { "<Leader>tc", "<Cmd>Telescope commands<CR>", desc = "Commands" },
      { "<Leader>tk", "<Cmd>Telescope keymaps<CR>", desc = "Keymaps" },
      { "<Leader>tg", "<Cmd>Telescope git_commits<CR>", desc = "Git commits" },
      { "<Leader>x", "<Cmd>Telescope diagnostics<CR>", desc = "Diagnostics list" },
      { "<Leader>o", "<Cmd>Telescope lsp_document_symbols<CR>", desc = "Symbol outline" },
    },
    config = function()
      require("telescope").setup()
      require("telescope").load_extension("file_browser")
    end,
  },
}
