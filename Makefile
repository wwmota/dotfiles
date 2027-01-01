# Usage
# $ sudo apt install make
# $ mkdir -p ~/.ghq/github.com/wwmota && cd ~/.ghq/github.com/wwmota && git clone https://github.com/wwmota/dotfiles && cd dotfiles
# $ make init
# $ exit  # ログインし直す
# $ make gh-login  # pushするマシンだけ
#
# 2回目以降は `make update` で更新する
# ターゲットの一覧は `make help` で表示する
#
# Claude CLI は以下を実行したマシンにだけインストールされる (make init の前に実行してよい)
# $ mkdir -p ~/.config/dotfiles && echo 'INSTALL_CLAUDE = 1' >> ~/.config/dotfiles/local.mk

PYTHON_VERSION ?= 3.15
PYTHON_TOOLS = mypy pre-commit ruff
# サプライチェーン攻撃対策。公開から7日たっていない版は入れない
# uv.tomlに書くと各プロジェクトのuv.lockにも記録されるので、ここだけで指定する
PYTHON_TOOLS_EXCLUDE_NEWER = 7 days

# PATHに依存しないよう絶対パスで呼ぶ
UV := $(HOME)/.local/bin/uv
# miseで入れたツールを使う。更新直後はシェルのPATHが古いバージョンを指すため mise exec を通す
MISE := $(HOME)/.local/bin/mise

.DEFAULT_GOAL := help

# マシン固有の設定 (Git管理外、なくてもよい)
# Claude CLIを入れるマシンでは INSTALL_CLAUDE = 1 を書く
-include $(HOME)/.config/dotfiles/local.mk

.PHONY: help
help: ## ターゲットの一覧を表示する
	@awk -F ':.*## ' '/^[a-z-]+:.*## / { printf "  %-24s %s\n", $$1, $$2 }' $(firstword $(MAKEFILE_LIST))

# まとめて実行するもの

.PHONY: init
init: ## 新しいマシンをセットアップする
init: apt-update \
      apt-install \
      docker \
      chsh \
      mise \
      chezmoi-apply \
      tools

.PHONY: update
# pullで変わったMakefileを使うため、続きは別のmakeで実行する
update: pull ## dotfilesとすべてのツールを更新する
	$(MAKE) apt-update apt-install chezmoi-apply tools

.PHONY: tools
tools: ## apt以外のツールを更新する
tools: uv \
       python \
       uv-tool \
       mise \
       mise-tools \
       sheldon-plugins-update \
       lazy \
       $(if $(filter 1,$(INSTALL_CLAUDE)),claude)

.PHONY: languages
languages: ## PythonとNode.jsなどを更新する
languages: python \
           mise-tools

# システム

.PHONY: apt-update
apt-update: ## aptのパッケージを更新する
	sudo apt update
	sudo apt upgrade -y
	sudo apt autoremove -y
	sudo apt autoclean

.PHONY: apt-install
apt-install: ## aptのパッケージをインストールする
	sudo apt install -y build-essential nkf htop jq pngquant sqlite3 tig tree unzip wl-clipboard zip zsh

.PHONY: docker
docker: ## Dockerをインストールする
	sudo apt update
	sudo apt install -y ca-certificates curl
	sudo install -m 0755 -d /etc/apt/keyrings
	sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
	sudo chmod a+r /etc/apt/keyrings/docker.asc
	. /etc/os-release && printf '%s\n' \
		"Types: deb" \
		"URIs: https://download.docker.com/linux/ubuntu" \
		"Suites: $${UBUNTU_CODENAME:-$$VERSION_CODENAME}" \
		"Components: stable" \
		"Architectures: $$(dpkg --print-architecture)" \
		"Signed-By: /etc/apt/keyrings/docker.asc" \
		| sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null
	sudo apt update
	sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
	sudo usermod -aG docker $(USER)

.PHONY: chsh
chsh: ## ログインシェルをzshにする
	chsh -s $(shell which zsh)

# dotfiles

.PHONY: pull
pull: ## このリポジトリを最新にする
	git pull --ff-only

.PHONY: chezmoi-apply
# chezmoiが参照する場所をこのリポジトリにする設定 (.chezmoi.toml.tmpl) も毎回生成する
chezmoi-apply: ## このリポジトリのdotfilesを配置する
	$(MISE) exec chezmoi -- chezmoi init --source $(CURDIR) --apply --force

# GitHub

.PHONY: gh-login
# 認証情報は.gitconfigの設定でgitからも使われる。対話が必要なのでinitには含めない
gh-login: ## GitHubにログインし、git pushできるようにする (マシンごとに1回)
	@if $(MISE) exec -- gh auth status -h github.com > /dev/null 2>&1; then \
	  echo "ログイン済みです"; \
	else \
	  $(MISE) exec -- gh auth login -h github.com -p https -w; \
	fi
	@$(MISE) exec -- gh auth status -h github.com

# ツール

.PHONY: uv
uv: ## uvをインストール・更新する
	if [ ! -e $(UV) ]; then \
	  curl -LsSf https://astral.sh/uv/install.sh | sh; \
	else \
	  $(UV) self update; \
	fi

.PHONY: python
python: ## Pythonをインストール・更新する
	$(UV) python install --upgrade $(PYTHON_VERSION)

.PHONY: uv-tool
uv-tool: ## Python製のツールをインストール・更新する
	@set -e; for tool in $(PYTHON_TOOLS); do \
	  $(UV) tool install --upgrade --exclude-newer "$(PYTHON_TOOLS_EXCLUDE_NEWER)" "$$tool"; \
	done

.PHONY: mise
mise: ## miseをインストール・更新する
	if [ ! -e $(MISE) ]; then \
	  curl -fsSL https://mise.run | sh; \
	else \
	  $(MISE) self-update -y; \
	fi

.PHONY: mise-tools
# 一部のツールが失敗しても (APIの回数制限など) 後続の処理を続ける
mise-tools: ## dot_config/mise/config.toml のツールをインストール・更新する
	-$(MISE) install
	-$(MISE) upgrade

.PHONY: sheldon-plugins-update
sheldon-plugins-update: ## zshのプラグインを更新する
	$(MISE) exec -- sheldon lock --update

.PHONY: lazy
lazy: ## Neovimのプラグインとパーサーを更新する
	$(MISE) exec -- nvim --headless "+Lazy! sync" +qa
	$(MISE) exec -- nvim --headless "+TSSync" +qa

.PHONY: claude
claude: ## Claude CLIをインストール・更新する (toolsに含めるかは設定次第)
	if [ ! -e ~/.local/bin/claude ]; then \
	  curl -fsSL https://claude.ai/install.sh | bash; \
	else \
	  ~/.local/bin/claude update; \
	fi
