#!/bin/sh
set -e

DOWNLOAD_URL="https://github.com/kilbiller/work-setup/archive/master.tar.gz"
NODEJS_VERSION=22
PHP_VERSION=8.3

# Create temp directory
test -z "$TMPDIR" && TMPDIR="$(mktemp -d)"

# Download repo
if [ -z "$DEV" ]; then
  curl -sL $DOWNLOAD_URL -o /tmp/work-setup.tar.gz
  tar -xf /tmp/work-setup.tar.gz --strip-components=1 -C "$TMPDIR"
  rm -f /tmp/work-setup.tar.gz
else
  cp -r . "$TMPDIR"
fi

# Use sudo without filling password everytime
echo "$USER ALL=(ALL) NOPASSWD: ALL" | (sudo su -c 'EDITOR="tee" visudo -f /etc/sudoers.d/auto_sudo')

# Install fonts
sudo apt-get install -y fontconfig
mkdir -p "$HOME"/.fonts
cp -r "$TMPDIR"/fonts "$HOME"/.fonts
fc-cache -v

# ssh
mkdir -p "$HOME/.ssh"
cp "$TMPDIR"/ssh/config "$HOME/.ssh/config"

# Install fish
sudo add-apt-repository -y --update ppa:fish-shell/release-4
sudo apt install -y curl fish
mkdir -p "$HOME/.config/fish"
cp "$TMPDIR"/fish/config.fish "$HOME/.config/fish/config.fish"
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher
cp "$TMPDIR"/fish/fish_plugins "$HOME/.config/fish/fish_plugins"
mkdir -p "$HOME/.config/fish/functions"
cp "$TMPDIR"/fish/functions/fish_user_key_bindings.fish "$HOME/.config/fish/functions/fish_user_key_bindings.fish"

# tmux
sudo apt-get install -y tmux git
cp "$TMPDIR"/tmux/tmux.conf "$HOME/.tmux.conf"
test -d "$HOME/.tmux/plugins/tpm" || git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
tmux new-session -d -s tpm-install && "$HOME/.tmux/plugins/tpm/bin/install_plugins" && tmux kill-session -t tpm-install

# Change default shell
sudo chsh "$USER" -s "$(which fish)"

# Neovim
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
sudo ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim
sh -c 'curl -fLo "${XDG_DATA_HOME:-$HOME/.local/share}"/nvim/site/autoload/plug.vim --create-dirs \
       https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
mkdir -p "$HOME/.config/nvim"
cp "$TMPDIR"/neovim/init.vim "$HOME/.config/nvim/init.vim"
nvim --headless +PlugInstall +qall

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

# bat
sudo apt-get install -y bat

# eza
sudo mkdir -p /etc/apt/keyrings
wget -qO- https://raw.githubusercontent.com/eza-community/eza/main/deb.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/gierens.gpg
echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" | sudo tee /etc/apt/sources.list.d/gierens.list
sudo chmod 644 /etc/apt/keyrings/gierens.gpg /etc/apt/sources.list.d/gierens.list
sudo apt update
sudo apt install -y eza

# fd
sudo apt install -y fd-find

# vscode
if ! grep -q microsoft /proc/version; then # Not in wsl
  curl https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor >"$TMPDIR"/microsoft.gpg
  sudo install -o root -g root -m 644 "$TMPDIR"/microsoft.gpg /etc/apt/trusted.gpg.d/
  sudo sh -c 'echo "deb [arch=amd64] https://packages.microsoft.com/repos/vscode stable main" > /etc/apt/sources.list.d/vscode.list'
  sudo apt-get update
  sudo apt-get install -y code
fi

# nodejs
echo "Installing node-${NODEJS_VERSION}..."
sudo apt-get install -y curl unzip
curl -fsSL https://fnm.vercel.app/install | bash -s -- --skip-shell
mkdir -p "$HOME/.config/fish/conf.d"
printf 'fish_add_path "$HOME/.local/share/fnm"\nfnm env --use-on-cd --shell fish | source' > "$HOME/.config/fish/conf.d/fnm.fish"
"$HOME/.local/share/fnm/fnm" install ${NODEJS_VERSION}

# php
echo "Installing php${PHP_VERSION}..."
sudo add-apt-repository -y --update ppa:ondrej/php
# cli only (no fpm/cgi/apache locally)
sudo apt-get install -y php${PHP_VERSION}-cli php${PHP_VERSION}-dev php${PHP_VERSION}-curl php${PHP_VERSION}-gd php${PHP_VERSION}-mbstring php${PHP_VERSION}-xml php${PHP_VERSION}-zip

# composer
echo "Installing composer..."
php -r "copy('https://getcomposer.org/installer', '$TMPDIR/composer-setup.php');"
sudo php "$TMPDIR"/composer-setup.php --install-dir=/usr/local/bin --filename=composer

# ansible
echo "Installing ansible..."
sudo apt-add-repository --yes --update ppa:ansible/ansible
sudo apt install -y ansible

# Cleanup
rm -rf "$TMPDIR"
