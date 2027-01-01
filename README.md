# dotfiles

WSL (Ubuntu) 用の設定。設定ファイルは [chezmoi](https://www.chezmoi.io/)、コマンドラインツールは [mise](https://mise.jdx.dev/) で管理する。

## 使い方

初回のセットアップ手順は [Makefile](./Makefile) の冒頭を参照。

| コマンド | 動作 |
| --- | --- |
| `make update` | dotfilesとすべてのツールを更新する |
| `make chezmoi-apply` | 設定の変更を手元に反映する (commitやpushは不要) |
| `make chezmoi-apply mise-tools` | `dot_config/mise/config.toml` に追加したツールを入れる |
| `make gh-login` | `git push` できるようにする (マシンごとに1回) |
| `make help` | すべてのコマンドを表示する |

サプライチェーン攻撃対策として、mise、npm、pnpmと `make uv-tool` では、公開から7日たっていない版を入れない。急ぐときは `mise upgrade --minimum-release-age 0s ツール名` で外せる。

## シェルの関数

| コマンド | 動作 |
| --- | --- |
| `gf` | ghqのリポジトリを選んで移動 |
| `fbat` / `fvim` | ファイルを選んで表示 / 編集 |
| `fgsw` | Gitのブランチを選んで切り替え |
| `fdrm` / `fdrmi` / `fdvrm` | Dockerのコンテナ / イメージ / ボリュームを選んで削除 |
| `lsi` | 画像を一覧表示 (Windows Terminal 1.22以降) |

## Neovim

設定は `dot_config/nvim/lua/` にある。`config/` が基本設定、`plugins/` が用途別のプラグイン。

| 対象 | 追加する場所 | 更新 |
| --- | --- | --- |
| プラグイン ([lazy.nvim](https://github.com/folke/lazy.nvim)) | `plugins/*.lua` | `make lazy` |
| 構文解析のパーサー (Treesitter) | `plugins/coding.lua` の `parsers` | `make lazy` |
| LSPサーバー (Mason) | `plugins/lsp.lua` の `ensure_installed` | `<Leader>m` の画面で `U` |

### 主なキーマップ

`<Leader>` は `,`。すべてのキーは `<Leader>w` で表示する。

| 分類 | キー | 動作 |
| --- | --- | --- |
| 検索 | `<Leader>tf` / `<Leader>tl` | ファイル名 / 全文 |
| | `<C-e>` / `<C-p>` | ファイラー / 最近使ったファイル |
| | `<Leader>tt` | TODOコメント |
| 移動 | `<Tab>` / `<S-Tab>` | 次 / 前のバッファ |
| | `<Leader>h` | 画面内の文字へジャンプ |
| 編集 | `gcc` / 選択して `gc` | コメントの切り替え |
| | `<C-l>` / `<CR>` (挿入モード) | 補完を表示 / 確定 |
| コード | `gd` / `gh` / `K` | 定義 / 参照 / ドキュメント |
| | `grn` / `<Leader>ca` | リネーム / コードアクション |
| | `<Leader>o` | アウトライン |
| 診断 | `[e` / `]e` | 前 / 次 |
| | `<Leader>cd` / `<Leader>x` | 詳細 / 一覧 |
| Git | `[h` / `]h` | 前 / 次の変更 |
| | `<Leader>gp` / `<Leader>gb` | 変更内容 / blame |
| | `<Leader>gg` | Neogit |
| 実行 | `<C-\>` | ターミナル (`<Esc>` でノーマルモード) |
| | `<Leader>p` | 今のファイルをPythonで実行 |
