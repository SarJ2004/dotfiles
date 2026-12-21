# dotfiles

Windows and Linux configs in one repo, symlinked from here into place.
Shared configs (Neovim, starship, git, cava) are the same files on both systems;
each OS has its own linker: `install.ps1` on Windows, `install.sh` on Linux.

| Folder | What | Windows | Linux |
|---|---|---|---|
| `nvim/` | LazyVim config | `%LOCALAPPDATA%\nvim` | `~/.config/nvim` |
| `starship/` | starship prompt (Catppuccin Frappé) | `~\.config\starship.toml` | `~/.config/starship.toml` |
| `git/` | `.gitconfig`, global ignore | `~\.gitconfig`, `~\.config\git\ignore` | `~/.gitconfig`, `~/.config/git/ignore` |
| `cava/` | audio visualizer | `~\.config\cava` | `~/.config/cava` |
| `vscode/` | settings, keybindings, snippets, extension list — **snapshot only**, see below | `%APPDATA%\Code\User\` | — |
| `powershell/`, `windows-powershell/` | profiles (oh-my-posh `velvet`, PSReadLine, fzf helpers) | `~\Documents\…` | — |
| `windows-terminal/` | Windows Terminal settings | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_…\LocalState\` | — |
| `komorebi/` | komorebi + bar + whkd | `~\`, `~\.config\whkdrc` | — |
| `yasb/` | status bar config + styles | `~\.config\yasb\` | — |
| `winfetch/` | winfetch config | `~\.config\winfetch\` | — |
| `zsh/` | shell: history, aliases, tool hooks | — | `~/.zshrc` |
| `kitty/` | terminal | — | `~/.config/kitty` |
| `tmux/` | tmux: prefix Ctrl+A (herdr keeps Ctrl+B), mouse, vim keys, Catppuccin bar | — | `~/.config/tmux/tmux.conf` |
| `mise/` | user-level tools (neovim, lazygit, yazi, atuin, herdr…) | — | `~/.config/mise/config.toml` |
| `bootstrap/` | `system.sh`: one-time root setup for the Debian homelab box | — | run with sudo |

## New machine

Windows (PowerShell):

```powershell
git clone https://github.com/<you>/dotfiles $HOME\dotfiles
cd $HOME\dotfiles
./install.ps1 -WhatIf   # preview
./install.ps1           # existing files are moved to *.bak-<timestamp>
```

Requires Developer Mode (Settings → System → For developers) or an admin shell for symlinks.

Linux (Debian):

```bash
git clone https://github.com/<you>/dotfiles ~/dotfiles
less ~/dotfiles/bootstrap/system.sh            # read it first
sudo ~/dotfiles/bootstrap/system.sh dev        # apt tools + zsh (other sections: homelab)
~/dotfiles/install.sh -n                       # preview
~/dotfiles/install.sh                          # existing files move to ~/.dotfiles-backup/<time>/
curl -fsSL https://mise.run | sh && ~/.local/bin/mise install
```

## Day to day

Edit configs normally — they're symlinks, so changes land in this repo. Then:

```powershell
~/dotfiles/sync.ps1      # Windows: snapshot VS Code, commit, pull --rebase, push
```

```bash
~/dotfiles/sync.sh       # Linux: commit, pull --rebase, push
```

To add a config, put it in a folder here and add one line to the link list in
`install.ps1` (Windows) and/or `install.sh` (Linux).

## VS Code

VS Code's built-in Settings Sync is the source of truth; it is not symlinked.
`sync.ps1` copies settings, keybindings, snippets and `code --list-extensions`
into `vscode/` one-way, so the repo has a record without fighting Settings Sync.

## Not in the repo (per-machine)

- `~/.gitconfig.local` — included by `.gitconfig`; put proxies, credential helpers etc. here.
  On Linux it holds the `gh auth git-credential` helper.
- `~/.zshrc.local` (Linux) — sourced last by `.zshrc`; machine-only aliases and secrets.
- `YASB_WEATHER_API_KEY` user env var — yasb weather widget reads it (`api_key: "env"`).
