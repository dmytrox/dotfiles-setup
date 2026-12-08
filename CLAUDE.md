# Instructions for Claude Code: set up this Mac from this repo

The user wants this machine configured exactly like their other MacBook. Do the following, in order, and report the result of each step.

1. **Check prerequisites.** Confirm macOS on Apple Silicon (`uname -m` = `arm64`); Ghostty's config hardcodes `/opt/homebrew/bin/tmux`. If it is Intel, change that path in `ghostty/config` to `/usr/local/bin/tmux` before installing. Ensure Xcode Command Line Tools exist (`xcode-select -p`); if not, run `xcode-select --install` and ask the user to finish the GUI prompt.

2. **Look before overwriting.** For each target in the README table that already exists and is not a symlink into this repo, show the user a short summary of what is there. `install.sh` moves them to `~/.dotfiles-backup/<timestamp>/`, so nothing is lost, but tell the user which files will be replaced and get their OK.

3. **Run `./install.sh`** from the repo root. Homebrew installation may prompt for the user's password: if it needs a sudo password, ask the user to run `! ./install.sh` themselves instead.

4. **Verify:**
   - `zsh -i -c 'which claude node tmux'` all resolve (claude under `~/.nvm/versions/node/`).
   - `ls -la ~/.zshrc ~/.config/ghostty ~/.config/tmux/tmux.conf` show symlinks into this repo.
   - `ls ~/.config/tmux/plugins` lists `tpm`, `tmux-pain-control`, `tmux-claude-hatch`.
   - `nvim --version | head -1` is 0.12 or newer, and `ls ~/.local/share/nvim/site/pack/core/opt` lists plugins after install.
   - `ls ~/Library/Fonts | grep -i PlemolJP` is non-empty.

5. **Tell the user** to quit Ghostty with Cmd+Q, run `tmux kill-server` if a tmux server is running, then reopen Ghostty, and to run `claude` once to log in.

Do not commit or push to this repo unless the user asks. Never add secrets (API keys, tokens, `.env` files) to it.
