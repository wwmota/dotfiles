-- leaderはプラグインのキーマップより先に設定する
vim.g.mapleader = ","
vim.g.maplocalleader = "\\"

-- 他言語で書かれたリモートプラグインは使わないので、providerを無効にする
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

-- vim.F.if_nil はNvim 0.15で削除されるが、bufferline.nvim と toggleterm.nvim がまだ使っている
-- 両プラグインが対応したら消す
if vim.nonnil then
  vim.F = vim.F or {}
  vim.F.if_nil = vim.nonnil
end

require("config.options")
require("config.keymaps")
require("config.lazy")
