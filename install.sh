#!/usr/bin/env bash
# Symlinks these dotfiles into place, installs Homebrew packages, nvm + Node, Claude Code and tmux plugins.
# Safe to re-run. Existing files are moved to ~/.dotfiles-backup/<timestamp>/ before being replaced.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

link() {  # link <repo-path> <target>
  local src="$REPO/$1" dst="$2"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then echo "ok      $dst"; return; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mkdir -p "$BACKUP"; mv "$dst" "$BACKUP/"; echo "backup  $dst -> $BACKUP/"
  fi
  mkdir -p "$(dirname "$dst")"; ln -s "$src" "$dst"; echo "linked  $dst"
}

# 1. Homebrew
if ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"
brew bundle --file="$REPO/Brewfile"

# 2. Dotfiles
link zsh/.zshenv   "$HOME/.zshenv"
link zsh/.zprofile "$HOME/.zprofile"
link zsh/.zshrc    "$HOME/.zshrc"
link ghostty       "$HOME/.config/ghostty"
link nvim          "$HOME/.config/nvim"
link lazygit/config.yml "$HOME/Library/Application Support/lazygit/config.yml"
link git/ignore    "$HOME/.config/git/ignore"
for f in "$REPO"/tmux/*.conf; do link "tmux/$(basename "$f")" "$HOME/.config/tmux/$(basename "$f")"; done

# 3. nvm + Node + Claude Code
export NVM_DIR="$HOME/.nvm"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  PROFILE=/dev/null bash -c "$(curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh)"
fi
set +u; . "$NVM_DIR/nvm.sh"
nvm install 24 && nvm alias default 24
command -v claude >/dev/null 2>&1 || npm install -g @anthropic-ai/claude-code
set -u

# 4. tmux plugins (TPM)
TPM="$HOME/.config/tmux/plugins/tpm"
[ -d "$TPM" ] || git clone https://github.com/tmux-plugins/tpm "$TPM"
"$TPM/bin/install_plugins"

# 5. Neovim plugins (vim.pack, pinned by nvim/nvim-pack-lock.json) and Mason tools
nvim --headless "+lua vim.defer_fn(function() vim.cmd('qa!') end, 120000)" || true

echo
echo "Done. Quit Ghostty fully (Cmd+Q), run 'tmux kill-server' if tmux is running, then reopen Ghostty."
