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
# node                   OK   OK     tools, languages
# sheldon                OK   OK     tools
# sheldon-plugins-update OK   OK     tools
# fzf                    OK   OK     tools
# uv                     OK   OK     tools
# uv-tool                OK   OK     tools
# mise                   OK   OK     tools
# rust-tools             OK   OK     tools
# tldr-update            OK   OK     tools
# neovim                 OK   OK     tools
# lazy                   OK   OK     tools
# claude                      OK     tools (opt-in)
#
# Claude CLI は以下を実行したマシンにだけインストールされる
# $ mkdir -p ~/.config/dotfiles && echo 'INSTALL_CLAUDE = 1' >> ~/.config/dotfiles/local.mk

PYTHON_VERSION ?= 3.15.3
NODE_VERSION ?= v26.15.1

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
      chsh

.PHONY: update
update: apt-update \
        tools \
        chezmoi-update

.PHONY: tools
tools: sheldon \
       sheldon-plugins-update \
       fzf \
       uv \
       python \
       mise \
       node \
       pnpm \
       uv-tool \
       rust-tools \
       neovim \
       lazy \
       $(if $(filter 1,$(INSTALL_CLAUDE)),claude)

.PHONY: languages
languages: python \
           node

.PHONY: apt-update
apt-update:
	sudo apt update
	sudo apt upgrade
	sudo apt autoremove
	sudo apt autoclean

.PHONY: apt-install
apt-install:
	sudo apt install -y nkf htop jq pngquant sqlite3 tig tree unzip zip zsh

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

.PHONY: node
node:
	mise use --global node@$(NODE_VERSION)

.PHONY: pnpm
pnpm:
	npx get-pnpm

define _install_rust_tool
	echo $1...
	echo before...
	-$1 --version
	$(eval tmp := $(shell mktemp -d))
	$(eval url := $(shell curl -s https://api.github.com/repos/$2/releases/latest | \
	                              grep browser_download_url | \
	                              grep -m1 $3 | \
	                              cut -d '"' -f 4))
	if [ $4 = tar.gz ]; then \
	  curl -L $(url) -o $(tmp)/output.tar.gz; \
	  tar zxf $(tmp)/output.tar.gz -C $(tmp); \
	elif [ $4 = tar.xz ]; then \
	  curl -L $(url) -o $(tmp)/output.tar.xz; \
	  tar -xf $(tmp)/output.tar.xz -C $(tmp); \
	elif [ $4 = zip ]; then \
	  curl -L $(url) -o $(tmp)/output.zip; \
	  unzip -q $(tmp)/output.zip -d $(tmp); \
	elif [ $4 = raw ]; then \
	  curl -L $(url) -o $(tmp)/$1; \
	fi
	$(eval filename := $(shell basename $(url) | sed -e s/.tar.gz// -e s/.tar.xz// -e s/.zip//)) \
	if [ $5 = A ]; then \
	  sudo mv $(tmp)/$(filename)/$1 /usr/local/bin/; \
	elif [ $5 = B ]; then \
	  sudo mv $(tmp)/$1 /usr/local/bin/; \
	elif [ $5 = C ]; then \
	  sudo mv $(tmp)/$(filename)/bin/$1 /usr/local/bin/; \
	fi
	sudo chmod +x /usr/local/bin/$1
	echo after...
	rm -rf $(tmp)
	$1 --version
endef

.PHONY: rust-tools
rust-tools:
	@$(call _install_rust_tool,bat,sharkdp/bat,x86_64-unknown-linux-musl,tar.gz,A)
	@$(call _install_rust_tool,chezmoi,twpayne/chezmoi,linux-musl_amd64.tar.gz,tar.gz,B)
	@$(call _install_rust_tool,delta,dandavison/delta,x86_64-unknown-linux-musl,tar.gz,A)
	@$(call _install_rust_tool,fd,sharkdp/fd,x86_64-unknown-linux-musl,tar.gz,A)
	@$(call _install_rust_tool,gh,cli/cli,linux_386.tar.gz,tar.gz,C)
	@$(call _install_rust_tool,ghq,x-motemen/ghq,ghq_linux_amd64.zip,zip,A)
	@$(call _install_rust_tool,herdr,herdrdev/herdr,herdr-linux-x86_64,raw,B)
	@$(call _install_rust_tool,lsd,lsd-rs/lsd,x86_64-unknown-linux-musl,tar.gz,A)
	@$(call _install_rust_tool,pastel,sharkdp/pastel,x86_64-unknown-linux-musl,tar.gz,A)
	@$(call _install_rust_tool,rg,BurntSushi/ripgrep,x86_64-unknown-linux-musl,tar.gz,A)
	@$(call _install_rust_tool,starship,starship/starship,x86_64-unknown-linux-musl,tar.gz,B)
	@$(call _install_rust_tool,watchexec,watchexec/watchexec,x86_64-unknown-linux-musl.tar.xz,tar.xz,A)
	@$(call _install_rust_tool,xsv,BurntSushi/xsv,x86_64-unknown-linux-musl,tar.gz,B)
	@$(call _install_rust_tool,zoxide,ajeetdsouza/zoxide,x86_64-unknown-linux-musl,tar.gz,B)

.PHONY: neovim
neovim:
	@echo before...
	-nvim --version
	$(eval tmp := $(shell mktemp -d))
	$(eval url := $(shell curl -s https://api.github.com/repos/neovim/neovim/releases/latest | \
	                              grep browser_download_url | \
	                              grep -m1 nvim-linux-x86_64.tar.gz | \
	                              cut -d '"' -f 4))
	curl -L ${url} -o ${tmp}/nvim-linux-x86_64.tar.gz
	tar zxf ${tmp}/nvim-linux-x86_64.tar.gz -C ${tmp}
	sudo rm -rf /usr/local/bin/nvim-linux-x86_64
	sudo mv ${tmp}/nvim-linux-x86_64 /usr/local/bin/
	sudo ln -sf /usr/local/bin/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim
	@echo after...
	rm -rf ${tmp}
	nvim --version

.PHONY: lazy
lazy:
	nvim --headless "+Lazy! sync" +qa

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
	chezmoi update --force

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
