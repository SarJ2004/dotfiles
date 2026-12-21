# dotfiles

Windows configs, symlinked from this repo into place.

| Folder | What | Lives at |
|---|---|---|
| `vscode/` | settings, keybindings, snippets, extension list — **snapshot only**, see below | `%APPDATA%\Code\User\` |
| `nvim/` | LazyVim config | `%LOCALAPPDATA%\nvim` |
| `powershell/`, `windows-powershell/` | profiles (oh-my-posh `velvet`, PSReadLine, fzf helpers) | `~\Documents\…` |
| `windows-terminal/` | Windows Terminal settings | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_…\LocalState\` |
| `starship/` | starship prompt | `~\.config\starship.toml` |
| `git/` | `.gitconfig`, global ignore | `~\.gitconfig`, `~\.config\git\ignore` |
| `komorebi/` | komorebi + bar + whkd | `~\`, `~\.config\whkdrc` |
| `yasb/` | status bar config + styles | `~\.config\yasb\` |
| `cava/` | audio visualizer | `~\.config\cava` |
| `winfetch/` | winfetch config | `~\.config\winfetch\` |

## New machine

```powershell
git clone https://github.com/<you>/dotfiles $HOME\dotfiles
cd $HOME\dotfiles
./install.ps1 -WhatIf   # preview
./install.ps1           # existing files are moved to *.bak-<timestamp>
```

Requires Developer Mode (Settings → System → For developers) or an admin shell for symlinks.

## Day to day

Edit configs normally — they're symlinks, so changes land in this repo. Then:

```powershell
~/dotfiles/sync.ps1      # commit, pull --rebase, push
```

## VS Code

VS Code's built-in Settings Sync is the source of truth; it is not symlinked.
`sync.ps1` copies settings, keybindings, snippets and `code --list-extensions`
into `vscode/` one-way, so the repo has a record without fighting Settings Sync.

## Not in the repo (per-machine)

- `~\.gitconfig.local` — included by `.gitconfig`; put proxies etc. here.
- `YASB_WEATHER_API_KEY` user env var — yasb weather widget reads it (`api_key: "env"`).
