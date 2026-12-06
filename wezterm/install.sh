#!/bin/sh
set -e
cd "$(dirname "$0")" || exit

is_wsl() { grep -qi microsoft /proc/version 2>/dev/null; }

copy_win_config() {
  # Windows stores its config in ~/.wezterm.lua. Ask Windows for its home dir:
  # the Windows user name can differ from the WSL one. cmd.exe runs from /mnt/c,
  # as it refuses a WSL (UNC) working dir
  win_home="$(wslpath "$(cd /mnt/c && cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')" 2>/dev/null || true)"
  if [ -n "$win_home" ] && [ -d "$win_home" ]; then
    cp wezterm.lua "$win_home/.wezterm.lua"
    echo "Copied wezterm.lua -> $win_home/.wezterm.lua"
  else
    echo "Could not find Windows home dir — copy wezterm.lua to %USERPROFILE%/.wezterm.lua manually"
  fi
}

case "$(uname -s)" in
MINGW*|MSYS*|CYGWIN*)
  # Windows (Git Bash)
  if command -v winget >/dev/null 2>&1; then
    winget install --id wez.wezterm --silent || echo "WezTerm seems already installed"
  else
    echo "winget not found — install WezTerm manually: https://wezterm.org/"
  fi
  cp wezterm.lua "${USERPROFILE:-$HOME}/.wezterm.lua"
  ;;
Linux*)
  if is_wsl; then
    # wezterm runs on the Windows host, not in WSL — install via WSL interop
    if command -v cmd.exe >/dev/null 2>&1; then
      (cd /mnt/c && cmd.exe /c "winget install --id wez.wezterm --silent") || echo "WezTerm seems already installed"
    else
      echo "WSL interop not available — install WezTerm on the Windows host: https://wezterm.org/"
    fi
    copy_win_config
  else
    # Ubuntu/Debian — install the latest .deb release
    url=$(curl -fsSL https://api.github.com/repos/wez/wezterm/releases/latest \
      | grep -o 'https://[^"]*amd64\.deb' | head -n1)
    curl -L "$url" -o /tmp/wezterm.deb
    sudo apt install -y /tmp/wezterm.deb
    rm /tmp/wezterm.deb
    mkdir -p "$HOME/.config/wezterm"
    cp wezterm.lua "$HOME/.config/wezterm"
  fi
  ;;
*)
  echo "Unsupported platform: $(uname -s) — install manually: https://wezterm.org/" >&2
  exit 1
  ;;
esac
