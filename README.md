# Work setup

Set up an Ubuntu machine (or WSL) for dev.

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
| `fonts/` | yes | Hack, into `~/.local/share/fonts` |
| `wezterm/` | no | run `sh wezterm/install.sh` (Windows, WSL or Ubuntu) |
| `alacritty/` | no | config only; copy to `%APPDATA%\alacritty\` on Windows or `~/.config/alacritty/` on Linux |

Also installs git, gh, git-recent (with fzf), bat, eza, fd, ripgrep, jq, node (via fnm), pnpm, php, composer and ansible, plus VS Code outside WSL. `bat` and `fd` are symlinked to Ubuntu's `batcat` and `fdfind`.
