SHELL=/bin/bash
.ONESHELL:

dotfiles:       gitconfig zshrc tmux_conf vimrc neovim terminal_theme k9s_theme zellij default_c_formatting bin gh_config ghostty direnv
dotfiles_linux: gitconfig zshrc tmux_conf vimrc neovim k9s_theme_linux zellij default_c_formatting bin gh_config direnv

bin:
	@mkdir -p ~/bin
	@cp -rv bin/. ~/bin

gh_config:
	@gh config set editor nvim

delta_theme:
	@mkdir -p ~/.config/delta 2>&- || true
	@curl -fsSL https://raw.githubusercontent.com/catppuccin/delta/main/catppuccin.gitconfig -o ~/.config/delta/catppuccin.gitconfig

gitconfig:
	@cp -v dotfiles/.gitconfig-github ~
	@cp -v dotfiles/.gitconfig-gitlab ~
	@cp -v dotfiles/.gitignore_global ~
	@[ -f ~/.gitconfig ] && mv -v ~/.gitconfig ~/.gitconfig.bak || true
	@cp -v dotfiles/.gitconfig ~
	@[ -f ~/.gitconfig.bak ] && nvim -O ~/.gitconfig ~/.gitconfig.bak || true
	@[ -f ~/.gitconfig.bak ] && rm ~/.gitconfig.bak || true

only_zshrc:
	@cp -v dotfiles/.zshrc ~

starship:
	@mkdir -p ~/.config
	@cp -v dotfiles/starship.toml ~/.config/starship.toml

zshrc: bat_theme zsh_syntax_highlighting glamor_theme starship
	@mkdir -p ~/.zsh/user
	@cp -v dotfiles/.zshrc ~
	# NOTE: this might not be needed anymore
	# @$$(brew --prefix)/opt/fzf/install

tmux_conf:
	@cp -v dotfiles/.tmux.conf ~

tmux_layouts: bin
	@cp -v tmux/layouts.sh ~/bin/
	@mkdir -p ~/.tmux-layouts
	@cp -v tmux/layouts/* ~/.tmux-layouts/

vimrc: vim_theme
	@cp -v dotfiles/.vimrc ~

default_c_formatting:
	@curl -fsSL https://raw.githubusercontent.com/torvalds/linux/master/.clang-format -o ~/.clang-format

neovim:
	@rm -rf ~/.config/nvim
	@mkdir -p ~/.config/nvim
	@cp -vr neovim/* ~/.config/nvim/

zellij:
	@mkdir -p ~/.config/zellij 2>&- || true
	@mkdir -p ~/.config/zellij/layouts 2>&- || true
	@cp -v dotfiles/zellij.kdl ~/.config/zellij/config.kdl
	@cp -vr dotfiles/zellij-layouts/* ~/.config/zellij/layouts

macOS_keyfix:
	@./scripts/macos-keyfix.sh

terminal_theme:
	@curl -fsSL https://raw.githubusercontent.com/catppuccin/iterm/main/colors/catppuccin-mocha.itermcolors -o ~/Desktop/catppuccin-mocha.itermcolors

bat_theme:
	@git clone https://github.com/catppuccin/bat.git
	@mkdir -p "$(shell bat --config-dir)/themes"
	@cp -v bat/themes/*.tmTheme "$(shell bat --config-dir)/themes"
	@bat cache --build
	@rm -rf bat

k9s_theme_linux:
	@git clone https://github.com/catppuccin/k9s.git ~/.config/k9s/skins/catppuccin --depth 1
	@cp -v ~/.config/k9s/skins/catppuccin/dist/catppuccin-mocha-transparent.yaml ~/.config/k9s/skins/catppuccin.yaml
	@rm -rf ~/.config/k9s/skins/catppuccin
	@mkdir -p ~/.config/k9s
	@cat <<EOF >~/.config/k9s/config.yaml
	k9s:
	  ui:
	    skin: catppuccin
	EOF

k9s_theme:
	@git clone https://github.com/catppuccin/k9s.git ~/Library/Application\ Support/k9s/skins/catppuccin --depth 1
	@cp -v ~/Library/Application\ Support/k9s/skins/catppuccin/dist/catppuccin-mocha-transparent.yaml ~/Library/Application\ Support/k9s/skins/catppuccin.yaml
	# this seems like it might be a bug
	@yq -i '.k9s.frame.crumbs.bgColor = "#eba0ac"' ~/Library/Application\ Support/k9s/skins/catppuccin.yaml
	@yq -i '.k9s.ui.skin = "catppuccin"' ~/Library/Application\ Support/k9s/config.yaml
	@rm -rf ~/Library/Application\ Support/k9s/skins/catppuccin

glamor_theme:
	@mkdir -p ~/.config/glamour/catppuccin
	@curl -L https://raw.githubusercontent.com/catppuccin/glamour/refs/heads/main/themes/catppuccin-mocha.json -o ~/.config/glamour/catppuccin/mocha.json

vim_theme:
	@mkdir -p ~/.vim
	@git clone https://github.com/catppuccin/vim.git
	@cp -rv vim/colors ~/.vim
	@rm -rf vim

zsh_plugin_dir:
	@mkdir -p ~/.zsh

zsh_user_config_dir: zsh_plugin_dir
	@mkdir -p ~/.zsh/user

zsh_syntax_highlighting: zsh_plugin_dir
	@git clone https://github.com/zsh-users/zsh-syntax-highlighting.git
	@rm -rf zsh-syntax-highlighting/.git
	@cp -r zsh-syntax-highlighting ~/.zsh
	@rm -rf zsh-syntax-highlighting

	@git clone https://github.com/catppuccin/zsh-syntax-highlighting.git
	@mkdir -p ~/.zsh/catppuccin
	@cp -v zsh-syntax-highlighting/themes/catppuccin_mocha-zsh-syntax-highlighting.zsh ~/.zsh/catppuccin
	@rm -rf zsh-syntax-highlighting

setup_mac:
	@./scripts/setup_mac.sh

setup_wsl:
	@./scripts/setup_wsl.sh

install_mac_dev_tools:
	@xcode-select --install

setup_gpg:
	@mkdir -p ~/.gnupg && chmod 700 ~/.gnupg
	@echo "pinentry-program $$(which pinentry-mac)" >> ~/.gnupg/gpg-agent.conf
	@killall gpg-agent || true

# might be needed for zoxide
# https://github.com/ajeetdsouza/zoxide
rebuild_zsh_completion_cache:
	@rm -f ~/.zcompdump*
	@zsh -ic 'autoload -Uz compinit && compinit'

ghostty:
	@case "$$(uname)" in \
		Darwin) mkdir -p ~/Library/Application\ Support/com.mitchellh.ghostty; \
			cp -v dotfiles/ghostty ~/Library/Application\ Support/com.mitchellh.ghostty/config ;; \
		Linux) mkdir -p ~/.config/ghostty; \
			cp -v dotfiles/ghostty ~/.config/ghostty/config ;; \
	esac

ghostty_linux_setup:
	@[[ "$$(uname)" == "Linux" ]] && { \
		mkdir -p ~/.config/ghostty/themes 2>&- || true; \
		curl -fsSL https://raw.githubusercontent.com/catppuccin/ghostty/refs/heads/main/themes/catppuccin-mocha.conf -o ~/.config/ghostty/themes/catppuccin-mocha.conf && \
		sed -i 's/\(theme = \).*$$/\1catppuccin-mocha.conf/' ~/.config/ghostty/config; \
		sed -i 's/\(font-size = \).*/\112/' ~/.config/ghostty/config; }

direnv:
	@mkdir -p ~/.config/direnv/ 2>&- || true
	@cp -v dotfiles/direnv.toml ~/.config/direnv/direnv.toml

clean:
	@rm -rf bat
	@rm -rf zsh-syntax-highlighting


.PHONY: dotfiles dotfiles_linux gitconfig zshrc tmux_conf tmux_layouts vimrc neovim macOS_keyfix bat_theme clean zsh_plugin_dir
.PHONY:	zsh_syntax_highlighting setup_mac setup_wsl terminal_theme install_mac_dev_tools rebuild_zsh_completion_cache
.PHONY:	k9s_theme vim_theme zsh_user_config_dir setup_gpg zellij only_zshrc k9s_theme_linux default_c_formatting
.PHONY:	starship bin delta_theme gh_config ghostty ghostty_linux_setup glamor_theme direnv
