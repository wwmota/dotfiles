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
    },
    config = function()
      require("telescope").setup()
      require("telescope").load_extension("file_browser")
    end,
  },
  {
    "smoka7/hop.nvim",
    version = "*",
    keys = {
      { "<Leader>h", "<Cmd>HopChar1<CR>", desc = "Hop to character" },
    },
    opts = {},
  },
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    event = { "BufReadPost", "BufNewFile" },
    keys = {
      { "<Leader>tt", "<Cmd>TodoTelescope<CR>", desc = "TODO comments" },
    },
    opts = {},
  },
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    keys = {
      { "<Leader>x", "<Cmd>Trouble diagnostics toggle<CR>", desc = "Diagnostics list" },
      { "<Leader>o", "<Cmd>Trouble symbols toggle<CR>", desc = "Symbol outline" },
    },
    opts = {},
  },
  {
    "RRethy/vim-illuminate",
    event = { "BufReadPost", "BufNewFile" },
  },
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    cmd = { "ToggleTerm", "TermExec" },
    keys = {
      { "<C-\\>", desc = "Toggle terminal" },
      { "<Leader>p", '<Cmd>TermExec cmd="python3 %"<CR>', desc = "Run with Python" },
    },
    opts = {
      open_mapping = "<C-\\>",
      on_open = function(term)
        local function map(lhs, rhs)
          vim.keymap.set("t", lhs, rhs, { buffer = term.bufnr })
        end
        map("<Esc>", [[<C-\><C-n>]])
        map("<C-w>h", "<Cmd>wincmd h<CR>")
        map("<C-w>j", "<Cmd>wincmd j<CR>")
        map("<C-w>k", "<Cmd>wincmd k<CR>")
        map("<C-w>l", "<Cmd>wincmd l<CR>")
      end,
    },
  },
}
