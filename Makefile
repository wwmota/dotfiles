# Usage
# $ sudo apt install make
# $ mkdir -p ~/.ghq/github.com/wwmota && cd ~/.ghq/github.com/wwmota && git clone https://github.com/wwmota/dotfiles && cd dotfiles
# $ make init
# $ exit
# $ cd ~/.ghq/github.com/wwmota/dotfiles
# $ make update
# $ exit

# target                 init update
# apt-update             OK   OK
# apt-install            OK
# chsh                   OK
# docker                 OK
# python                 OK   OK     tools, languages
# sheldon                OK   OK     tools
# sheldon-plugins-update OK   OK     tools
# fzf                    OK   OK     tools
# uv                     OK   OK     tools
# uv-tool                OK   OK     tools
# mise                   OK   OK     tools
# mise-tools             OK   OK     tools, languages (dot_config/mise/config.toml)
# tldr-update            OK   OK     tools
# lazy                   OK   OK     tools
# claude                      OK     tools (opt-in)
#
# Claude CLI は以下を実行したマシンにだけインストールされる
# $ mkdir -p ~/.config/dotfiles && echo 'INSTALL_CLAUDE = 1' >> ~/.config/dotfiles/local.mk

PYTHON_VERSION ?= 3.15.3

# miseで入れたツールを使う。更新直後はシェルのPATHが古いバージョンを指すため mise exec を通す
MISE := $(HOME)/.local/bin/mise

# マシン固有の設定 (Git管理外、なくてもよい)
# Claude CLIを入れるマシンでは INSTALL_CLAUDE = 1 を書く
-include $(HOME)/.config/dotfiles/local.mk

.PHONY: init
init: apt-update \
      apt-install \
      docker \
      sheldon \
      uv \
      mise \
      chezmoi-init \
      mise-tools \
      chsh

.PHONY: update
update: apt-update \
        chezmoi-update \
        tools

.PHONY: tools
tools: sheldon \
       sheldon-plugins-update \
       fzf \
       uv \
       python \
       mise \
       mise-tools \
       pnpm \
       uv-tool \
       lazy \
       $(if $(filter 1,$(INSTALL_CLAUDE)),claude)

.PHONY: languages
languages: python \
           mise-tools

.PHONY: apt-update
apt-update:
	sudo apt update
	sudo apt upgrade
	sudo apt autoremove
	sudo apt autoclean

.PHONY: apt-install
apt-install:
	sudo apt install -y nkf htop jq pngquant sqlite3 tig tree unzip wl-clipboard zip zsh

.PHONY: chsh
chsh:
	chsh -s $(shell which zsh)

.PHONY: sheldon
sheldon:
	curl --proto '=https' -fLsS https://rossmacarthur.github.io/install/crate.sh | bash -s -- --repo rossmacarthur/sheldon --to ~/.local/bin --force

.PHONY: sheldon-plugins-update
sheldon-plugins-update:
	sheldon lock --update

.PHONY: docker
docker:
	sudo apt update
	sudo apt install -y ca-certificates curl
	sudo install -m 0755 -d /etc/apt/keyrings
	sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
	sudo chmod a+r /etc/apt/keyrings/docker.asc
	sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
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

.PHONY: fzf
fzf:
	if [ ! -e ~/.fzf ]; then \
	  git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf; \
	  ~/.fzf/install --all; \
	else \
	  cd ~/.fzf && git pull && yes | ./install; \
	fi

.PHONY: uv
uv:
	if [ ! -e ~/.local/bin/uv ]; then \
	  curl -LsSf https://astral.sh/uv/install.sh | sh; \
	else \
	  uv self update; \
	fi

PYTHON_TOOLS = mypy pre-commit ruff
.PHONY: uv-tool
uv-tool:
	@for tool in $(PYTHON_TOOLS); do \
	  if [ ! -e ~/.local/bin/$$tool ]; then \
	    uv tool install "$$tool"; \
		else \
	    uv tool upgrade "$$tool"; \
		fi; \
	done
	uv tool list

.PHONY: python
python:
	uv python install $(PYTHON_VERSION)

.PHONY: mise
mise:
	if [ ! -e ~/.local/bin/mise ]; then \
	  curl -fsSL https://mise.run | sh; \
	  ~/.local/bin/mise --version; \
	else \
	  mise self-update; \
	fi

.PHONY: mise-tools
# 一部のツールが失敗しても (APIの回数制限など) 後続の処理を続ける
mise-tools:
	-$(MISE) install
	-$(MISE) upgrade

.PHONY: pnpm
pnpm:
	$(MISE) exec -- npx get-pnpm

.PHONY: lazy
lazy:
	$(MISE) exec -- nvim --headless "+Lazy! sync" +qa

.PHONY: claude
claude:
	if [ ! -e ~/.local/bin/claude ]; then \
	  curl -fsSL https://claude.ai/install.sh | bash; \
	else \
	  ~/.local/bin/claude update; \
	fi

.PHONY: neovim-setup
neovim-setup:
	npm install -g neovim
#	npm install -g tree-sitter-cli
#	-pyenv virtualenv $(PYTHON_VERSION) neovim
#	~/.pyenv/versions/neovim/bin/pip install neovim

.PHONY: chezmoi-init
chezmoi-init:
	sh -c "$$(curl -fsLS get.chezmoi.io)" -- init --apply https://github.com/wwmota/dotfiles.git
	rm -rf ./bin

.PHONY: chezmoi-init-command
chezmoi-init-command:
	chezmoi init --apply https://github.com/wwmota/dotfiles.git

.PHONY: chezmoi-update
chezmoi-update:
	$(MISE) exec -- chezmoi update --force

.PHONY: chezmoi-usage
chezmoi-usage:
	@echo chezmoi update
	@echo chezmoi add path/to/dotfile1
	@echo chezmoi edit path/to/dotfile_or_symlink
	@echo chezmoi diff
	@echo chezmoi -v apply
	@echo chezmoi cd
	@echo git add
	@echo git commit
	@echo git push

.PHONY: aws-cli
aws-cli:
	@echo before...
	-aws --version
	$(eval tmp := $(shell mktemp -d))
	curl https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip -o $(tmp)/awscliv2.zip
	unzip -q $(tmp)/awscliv2.zip -d $(tmp)
	sudo $(tmp)/aws/install --bin-dir /usr/local/bin --install-dir /usr/local/aws-cli --update
	@echo after...
	rm -rf $(tmp)
	aws --version
