# Work setup

Set up an Ubuntu machine, or Windows + WSL2, for dev. On WSL the terminal and fonts are installed on the Windows side (`windows/install.sh`); on plain Ubuntu, `linux/install.sh` installs them with VS Code.

## Install

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/kilbiller/work-setup/master/install.sh)"
```

## Dev

Run from the repo root to install your local checkout instead of `master`:

```bash
DEV=true sh install.sh
```

## What's included

| Folder | Installed by `install.sh` | Notes |
| --- | --- | --- |
| `fish/` | yes | config, fisher plugins, key bindings; fish becomes the default shell |
| `tmux/` | yes | config + tpm plugins; fish starts tmux automatically |
| `neovim/` | yes | `init.vim` with vim-plug |
| `ssh/` | yes | global options only; put hosts in `~/.ssh/config.d/` (an existing `~/.ssh/config` is moved there) |
| `fonts/` | yes | Hack: into `~/.local/share/fonts` on Ubuntu, into Windows (per user) on WSL |
| `wezterm/` | no | optional, see [WezTerm](#wezterm) |
| `alacritty/` | yes | installs Alacritty, its config and the nord theme: on Ubuntu from its PPA (`aslatter/ppa`), on WSL on the Windows host with winget, opening WSL |

Also installs git, gh, git-recent (with fzf), bat, eza, fd, ripgrep, jq, node (via fnm), pnpm, php, composer and ansible, plus VS Code on plain Ubuntu. `bat` and `fd` are symlinked to Ubuntu's `batcat` and `fdfind`.

## WezTerm

Optional, alongside Alacritty. Installs WezTerm and its config:

```bash
sh wezterm/install.sh
```

| Run from | Installs WezTerm | Config goes to |
| --- | --- | --- |
| WSL | on the Windows host, with winget | `%USERPROFILE%\.wezterm.lua` (the Windows home is asked from Windows, so it works when the Windows and WSL user names differ) |
| Windows (Git Bash) | with winget | `%USERPROFILE%\.wezterm.lua` |
| Ubuntu | latest `.deb` from the WezTerm GitHub releases | `~/.config/wezterm/wezterm.lua` |
