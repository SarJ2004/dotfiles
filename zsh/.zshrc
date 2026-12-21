# ~/.zshrc  (lives in ~/dotfiles/zsh, linked by install.sh)
# Every tool line checks the tool exists first, so this file works
# even before you've installed everything.

# ---- history and basics -------------------------------------------
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_reduce_blanks
setopt autocd interactive_comments
bindkey -e                                  # emacs-style keys (Ctrl+A, Ctrl+E)

autoload -Uz compinit && compinit
zstyle ':completion:*' menu select          # arrow through completions
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'   # case-insensitive

export EDITOR=nvim VISUAL=nvim
export PATH="$HOME/.local/bin:$PATH"

has() { command -v "$1" >/dev/null 2>&1; }

# ---- tool managers and prompt -------------------------------------
[ -x ~/.local/bin/mise ] && eval "$(~/.local/bin/mise activate zsh)"
has starship && eval "$(starship init zsh)"
has zoxide   && eval "$(zoxide init zsh)"     # z <part-of-dir> jumps there
has atuin    && eval "$(atuin init zsh)"      # Ctrl+R searches history
has direnv   && eval "$(direnv hook zsh)"     # per-folder env from .envrc
has fzf      && source <(fzf --zsh)           # Ctrl+T files, Alt+C dirs

# ---- aliases --------------------------------------------------------
# Debian renames fd -> fdfind and bat -> batcat
has fdfind && alias fd=fdfind
has batcat && alias bat=batcat
if has eza; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -la --icons --git --group-directories-first'
  alias lt='eza --tree --level=2 --icons'
else
  alias ll='ls -lah'
fi
alias v=nvim
alias lg=lazygit
alias gs='git status -sb'
alias ..='cd ..'
alias ...='cd ../..'

# yazi: quit with q and the shell follows you to the folder you were in
y() {
  local tmp="$(mktemp -t yazi-cwd.XXXXXX)" cwd
  yazi "$@" --cwd-file="$tmp"
  cwd="$(cat -- "$tmp")"
  [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && cd -- "$cwd"
  rm -f -- "$tmp"
}

# ---- plugins (from apt: zsh-autosuggestions zsh-syntax-highlighting) --
[ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ] && \
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
# syntax highlighting must be sourced last
[ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && \
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ---- machine-only settings and secrets (not in git) ------------------
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
