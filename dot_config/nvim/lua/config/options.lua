local opt = vim.opt

-- 表示
opt.number = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.scrolloff = 4

-- 検索 (大文字を含むときだけ大文字小文字を区別する)
opt.ignorecase = true
opt.smartcase = true

-- 分割
opt.splitright = true
opt.splitbelow = true

-- 編集
opt.undofile = true
opt.updatetime = 250

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = false,
  float = { border = "rounded", source = true },
})
