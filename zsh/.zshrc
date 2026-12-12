# Homebrew + ~/.local/bin (claude) on PATH; here rather than .zprofile so
# non-login shells, e.g. tmux panes, get them too
eval "$(/opt/homebrew/bin/brew shellenv)"

# python.org Python 3.12, only on machines that have it
py312="/Library/Frameworks/Python.framework/Versions/3.12/bin"
[ -d "$py312" ] && export PATH="$py312:$PATH"
unset py312
export PATH="$HOME/.local/bin:$PATH"

# nvm (moved from .zprofile so non-login shells, e.g. tmux panes, also get node/claude)
export NVM_DIR="$HOME/.nvm"
# drop an inherited nvm entry so nvm re-adds it first; otherwise Homebrew's node
# wins in nested shells (tmux panes), since brew shellenv above moved ahead of it
path=(${path:#$NVM_DIR/*})
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
