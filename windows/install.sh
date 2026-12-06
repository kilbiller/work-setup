#!/bin/sh
# Windows host, run from WSL through interop: fonts, alacritty. Called by install.sh with the repo dir.
set -e
REPO="$1"

# Run Windows programs from a Windows dir: cmd.exe refuses a WSL (UNC) working dir
win() { (cd /mnt/c && "$@"); }
# Linux path of a Windows environment variable, e.g. win_dir APPDATA
win_dir() { wslpath "$(win cmd.exe /c "echo %$1%" | tr -d '\r')"; }

APPDATA_DIR="$(win_dir APPDATA)"
LOCALAPPDATA_DIR="$(win_dir LOCALAPPDATA)"

# Fonts: per-user install (no admin), skipped when already installed for the user or system-wide
user_fonts="$LOCALAPPDATA_DIR/Microsoft/Windows/Fonts"
mkdir -p "$user_fonts"
for font in "Hack-Regular.ttf:Hack" "Hack-Bold.ttf:Hack Bold" "Hack-Italic.ttf:Hack Italic" "Hack-BoldItalic.ttf:Hack Bold Italic"; do
  file="${font%%:*}"
  name="${font#*:}"
  if [ -f "/mnt/c/Windows/Fonts/$file" ] || [ -f "$user_fonts/$file" ]; then
    continue
  fi
  cp "$REPO"/fonts/Hack-v3.003-ttf/ttf/"$file" "$user_fonts/$file"
  win reg.exe add 'HKCU\Software\Microsoft\Windows NT\CurrentVersion\Fonts' \
    /v "$name (TrueType)" /t REG_SZ /d "$(wslpath -w "$user_fonts/$file")" /f >/dev/null
done

# Alacritty
if ! win winget.exe list --id Alacritty.Alacritty --exact >/dev/null 2>&1; then
  win winget.exe install --id Alacritty.Alacritty --exact --silent --accept-package-agreements --accept-source-agreements
fi
# Config + theme, plus a shell section that opens WSL
mkdir -p "$APPDATA_DIR/alacritty"
cp "$REPO"/alacritty/nord.toml "$APPDATA_DIR/alacritty/"
{
  cat "$REPO"/alacritty/alacritty.toml
  printf '\n\n[terminal.shell]\nprogram = "wsl.exe"\nargs = ["~"]\n'
} >"$APPDATA_DIR/alacritty/alacritty.toml"
