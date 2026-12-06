#!/bin/sh
set -e

DOWNLOAD_URL="https://github.com/kilbiller/work-setup/archive/master.tar.gz"
NODEJS_VERSION=24
PHP_VERSION=8.3

# Create our own temp directory, removed on exit (even on failure)
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

# Download repo
if [ -z "$DEV" ]; then
  curl -fsSL "$DOWNLOAD_URL" | tar -xz --strip-components=1 -C "$WORKDIR"
else
  cp -r . "$WORKDIR"
fi

# Use sudo without filling password everytime
echo "$USER ALL=(ALL) NOPASSWD: ALL" | (sudo su -c 'EDITOR="tee" visudo -f /etc/sudoers.d/auto_sudo')

# ssh: the tracked config only has global options and includes ~/.ssh/config.d/*,
# where host entries live (machine-local, kept out of the repo)
mkdir -p "$HOME/.ssh/config.d"
chmod 700 "$HOME/.ssh" "$HOME/.ssh/config.d"
if [ -f "$HOME/.ssh/config" ] && ! grep -q '^Include config.d/' "$HOME/.ssh/config"; then
  # keep an existing config's hosts instead of overwriting them
  mv "$HOME/.ssh/config" "$HOME/.ssh/config.d/migrated-$(date +%Y%m%d%H%M%S)"
fi
cp "$WORKDIR"/ssh/config "$HOME/.ssh/config"
chmod 600 "$HOME/.ssh/config"

# Install fish
sudo add-apt-repository -y --update ppa:fish-shell/release-4
sudo apt install -y curl fish
mkdir -p "$HOME/.config/fish"
cp "$WORKDIR"/fish/config.fish "$HOME/.config/fish/config.fish"
cp "$WORKDIR"/fish/fish_plugins "$HOME/.config/fish/fish_plugins"
mkdir -p "$HOME/.config/fish/functions"
cp "$WORKDIR"/fish/functions/fish_user_key_bindings.fish "$HOME/.config/fish/functions/fish_user_key_bindings.fish"

# tmux
sudo apt-get install -y tmux git
cp "$WORKDIR"/tmux/tmux.conf "$HOME/.tmux.conf"
test -d "$HOME/.tmux/plugins/tpm" || git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
tmux new-session -d -s tpm-install && "$HOME/.tmux/plugins/tpm/bin/install_plugins" && tmux kill-session -t tpm-install

# Change default shell
sudo chsh "$USER" -s "$(which fish)"

# Neovim
curl -fsSL https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz -o "$WORKDIR"/nvim.tar.gz
sudo rm -rf /opt/nvim /opt/nvim-linux-x86_64
sudo tar -C /opt -xzf "$WORKDIR"/nvim.tar.gz
sudo ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim
sh -c 'curl -fLo "${XDG_DATA_HOME:-$HOME/.local/share}"/nvim/site/autoload/plug.vim --create-dirs \
       https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
mkdir -p "$HOME/.config/nvim"
cp "$WORKDIR"/neovim/init.vim "$HOME/.config/nvim/init.vim"
# PlugClean! drops plugins no longer in init.vim, or on another branch than it asks for
nvim --headless +'PlugClean!' +PlugUpdate +qall
# treesitter parsers are compiled locally: needs a C compiler and the tree-sitter CLI
# (the official binary: Ubuntu's package is too old)
sudo apt-get install -y build-essential
curl -fsSL https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz | gunzip >"$WORKDIR"/tree-sitter
sudo install -m 755 "$WORKDIR"/tree-sitter /usr/local/bin/tree-sitter
nvim --headless -c "lua require('nvim-treesitter').install(vim.g.ts_parsers):wait(300000)" +qall

# git
sudo apt-get install -y git

# Set git config if not already
if test -z "$(git config --global --get user.email)"; then
  echo "What is your git email ?"
  read -r git_email
  echo "What is your git name ?"
  read -r git_name

  git config --global user.email "$git_email"
  git config --global user.name "$git_name"
fi
git config --global core.editor nvim
git config --global push.autoSetupRemote true
git config --global rerere.enabled true

# gh (github cli), also used as git's credential helper for github
sudo mkdir -p -m 755 /etc/apt/keyrings
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null
sudo chmod 644 /etc/apt/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list
sudo apt-get update
sudo apt-get install -y gh

# git recent (browse recent branches, needs fzf)
sudo apt-get install -y fzf
sudo curl -fsSL https://raw.githubusercontent.com/paulirish/git-recent/master/git-recent -o /usr/local/bin/git-recent
sudo chmod 755 /usr/local/bin/git-recent

# bat (ubuntu names it batcat)
sudo apt-get install -y bat
sudo ln -sf /usr/bin/batcat /usr/local/bin/bat

# ripgrep, jq
sudo apt-get install -y ripgrep jq

# eza
sudo mkdir -p /etc/apt/keyrings
wget -qO- https://raw.githubusercontent.com/eza-community/eza/main/deb.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/gierens.gpg
echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" | sudo tee /etc/apt/sources.list.d/gierens.list
sudo chmod 644 /etc/apt/keyrings/gierens.gpg /etc/apt/sources.list.d/gierens.list
sudo apt update
sudo apt install -y eza

# fd (ubuntu names it fdfind)
sudo apt install -y fd-find
sudo ln -sf /usr/bin/fdfind /usr/local/bin/fd

# nodejs
echo "Installing node-${NODEJS_VERSION}..."
sudo apt-get install -y curl unzip
curl -fsSL https://fnm.vercel.app/install | bash -s -- --skip-shell
mkdir -p "$HOME/.config/fish/conf.d"
printf 'fish_add_path "$HOME/.local/share/fnm"\nfnm env --use-on-cd --shell fish | source' > "$HOME/.config/fish/conf.d/fnm.fish"
"$HOME/.local/share/fnm/fnm" install ${NODEJS_VERSION}
"$HOME/.local/share/fnm/fnm" default ${NODEJS_VERSION}

# pnpm (standalone, in ~/.local/share/pnpm; config.fish already puts it on PATH)
curl -fsSL https://get.pnpm.io/install.sh | PNPM_NO_MODIFY_PATH=1 sh -

# php
echo "Installing php${PHP_VERSION}..."
curl -fsSL https://packages.sury.org/debsuryorg-archive-keyring.deb -o "$WORKDIR"/debsuryorg-archive-keyring.deb
sudo dpkg -i "$WORKDIR"/debsuryorg-archive-keyring.deb
echo "deb [signed-by=/usr/share/keyrings/debsuryorg-archive-keyring.gpg] https://packages.sury.org/php/ $(. /etc/os-release && echo "$VERSION_CODENAME") main" | sudo tee /etc/apt/sources.list.d/sury-php.list
sudo apt-get update
# cli only (no fpm/cgi/apache locally)
sudo apt-get install -y php${PHP_VERSION}-cli php${PHP_VERSION}-dev php${PHP_VERSION}-curl php${PHP_VERSION}-gd php${PHP_VERSION}-mbstring php${PHP_VERSION}-xml php${PHP_VERSION}-zip

# composer
echo "Installing composer..."
php -r "copy('https://getcomposer.org/installer', '$WORKDIR/composer-setup.php');"
sudo php "$WORKDIR"/composer-setup.php --install-dir=/usr/local/bin --filename=composer

# ansible
echo "Installing ansible..."
sudo apt-add-repository --yes --update ppa:ansible/ansible
sudo apt install -y ansible

# Desktop side: on WSL the terminal and fonts live on the Windows host
if grep -qi microsoft /proc/version; then
  sh "$WORKDIR"/windows/install.sh "$WORKDIR"
else
  sh "$WORKDIR"/linux/install.sh "$WORKDIR"
fi
