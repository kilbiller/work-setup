#!/bin/sh
# Plain Ubuntu desktop: fonts, alacritty, vscode. Called by install.sh with the repo dir.
set -e
REPO="$1"

# Fonts
sudo apt-get install -y fontconfig
mkdir -p "$HOME/.local/share/fonts"
cp -r "$REPO"/fonts/. "$HOME/.local/share/fonts/"
fc-cache -f

# Alacritty from its PPA: Ubuntu's own package is too old.
# The PPA only builds new versions for recent Ubuntu releases (noble stays on 0.15.1)
sudo add-apt-repository -y --update ppa:aslatter/ppa
sudo apt-get install -y alacritty
mkdir -p "$HOME/.config/alacritty"
cp "$REPO"/alacritty/alacritty.toml "$REPO"/alacritty/nord.toml "$HOME/.config/alacritty/"

# VS Code
curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor >"$REPO"/microsoft.gpg
sudo install -o root -g root -m 644 "$REPO"/microsoft.gpg /etc/apt/trusted.gpg.d/
echo "deb [arch=amd64] https://packages.microsoft.com/repos/vscode stable main" | sudo tee /etc/apt/sources.list.d/vscode.list
sudo apt-get update
sudo apt-get install -y code
