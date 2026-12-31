# dotfiles

[chezmoi](https://www.chezmoi.io/) で管理している。セットアップ手順は [Makefile](./Makefile) の冒頭を参照。

chezmoiはこのリポジトリを直接参照する。設定を変えたら `make chezmoi-apply` で手元に反映でき、pushは不要。

コマンドラインツールは [mise](https://mise.jdx.dev/) で管理する。追加するときは `dot_config/mise/config.toml` に書いて `make chezmoi-apply mise-tools` を実行する。

# Neovim

プラグインは [lazy.nvim](https://github.com/folke/lazy.nvim) で管理する。`make lazy` または `:Lazy sync` で更新する。

| ファイル | 内容 |
| --- | --- |
| `lua/config/options.lua` | オプション |
| `lua/config/keymaps.lua` | プラグインに依存しないキーマップ |
| `lua/plugins/ui.lua` | 見た目 |
| `lua/plugins/editor.lua` | 検索、移動、ターミナル |
| `lua/plugins/coding.lua` | Treesitter、コメント、補完 |
| `lua/plugins/lsp.lua` | LSP |
| `lua/plugins/git.lua` | Git |

## キーマップ

`<Leader>` は `,`。`<Leader>w` で一覧を表示する。

| キー | 動作 |
| --- | --- |
| `gcc` / `gc` + 移動 / 選択して `gc` | コメントの切り替え |
| `<C-e>` / `<C-p>` | ファイラー / 最近使ったファイル |
| `<Tab>` / `<S-Tab>` | 次 / 前のバッファ |
| `<Leader>tf` / `<Leader>tl` | ファイル検索 / 全文検索 |
| `<Leader>tt` | TODOコメント一覧 |
| `<Leader>h` | 画面内の文字へジャンプ |
| `gd` / `gh` / `K` | 定義 / 参照 / ドキュメント |
| `grn` / `<Leader>ca` | リネーム / コードアクション |
| `[e` / `]e` / `<Leader>cd` | 前 / 次の診断 / 診断の詳細 |
| `<Leader>x` / `<Leader>o` | 診断一覧 / アウトライン |
| `[h` / `]h` / `<Leader>gp` / `<Leader>gb` | 前 / 次の変更 / 変更内容 / blame |
| `<Leader>gg` | Neogit |
| `<C-\>` | ターミナル |
| `<C-l>` / `<CR>` (挿入モード) | 補完を表示 / 確定 |
