#!/usr/bin/env bash
# Linux counterpart of install.ps1: symlink configs from this repo into place.
#   ./install.sh            link everything in LINKS below
#   ./install.sh -n         dry run: show what would change
# Safe to re-run. Anything in the way is moved to ~/.dotfiles-backup/<time>/
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"

# repo path                      -> target   (shared folders first, then Linux-only)
LINKS=(
  "nvim                          $HOME/.config/nvim"
  "starship/starship.toml        $HOME/.config/starship.toml"
  "git/.gitconfig                $HOME/.gitconfig"
  "git/ignore                    $HOME/.config/git/ignore"
  "cava                          $HOME/.config/cava"
  "zsh/.zshrc                    $HOME/.zshrc"
  "kitty                         $HOME/.config/kitty"
  "tmux/tmux.conf                $HOME/.config/tmux/tmux.conf"
  "mise/config.toml              $HOME/.config/mise/config.toml"
)

DRY=0; [ "${1:-}" = "-n" ] && DRY=1
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
run() { if [ $DRY = 1 ]; then echo "    would: $*"; else "$@"; fi; }

# Keep this machine's existing git settings (e.g. the gh credential helper)
if [ -f "$HOME/.gitconfig" ] && [ ! -L "$HOME/.gitconfig" ] && [ ! -e "$HOME/.gitconfig.local" ]; then
  run cp "$HOME/.gitconfig" "$HOME/.gitconfig.local"
  echo "kept old ~/.gitconfig settings in ~/.gitconfig.local"
fi

for entry in "${LINKS[@]}"; do
  read -r rel dst <<<"$entry"
  src="$REPO/$rel"
  [ -e "$src" ] || { echo "  missing $rel (skipped)"; continue; }
  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$src" ]; then
    echo "  ok      ${dst/#$HOME/~}"; continue
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    rel_dst="${dst#$HOME/}"
    run mkdir -p "$BACKUP/$(dirname "$rel_dst")"
    run mv "$dst" "$BACKUP/$rel_dst"
    echo "  backup  ${dst/#$HOME/~}  ->  ${BACKUP/#$HOME/~}"
  fi
  parent="$(dirname "$dst")"
  if [ -L "$parent" ] && [ ! -e "$parent" ]; then   # stale link where a folder should be
    run mkdir -p "$BACKUP/$(dirname "${parent#$HOME/}")"
    run mv "$parent" "$BACKUP/${parent#$HOME/}"
    echo "  backup  ${parent/#$HOME/~} (broken link)"
  fi
  run mkdir -p "$parent"
  run ln -s "$src" "$dst"
  echo "  linked  ${dst/#$HOME/~}  ->  $rel"
done
[ $DRY = 1 ] && echo "(dry run, nothing changed)"
echo "done."
