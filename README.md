# dotfiles-setup

My macOS terminal setup: Ghostty + tmux (with TPM plugins) + zsh + nvm/Node + Claude Code.

| Path in repo | Installed to |
|---|---|
| `zsh/.zshenv`, `zsh/.zprofile`, `zsh/.zshrc` | `~/` |
| `ghostty/` | `~/.config/ghostty` (whole folder symlinked) |
| `tmux/*.conf` | `~/.config/tmux/` (each file symlinked; `plugins/` is managed by TPM) |
| `Brewfile` | Ghostty, PlemolJP Nerd Font, tmux, fzf, jq, git |

## Install on a new Mac

```sh
git clone https://github.com/dmytrox/dotfiles-setup.git ~/dotfiles-setup
~/dotfiles-setup/install.sh
```

Or open Claude Code in `~/dotfiles-setup` and say: **"set up this machine"**. It follows `CLAUDE.md`.

Files are symlinked, so editing them in `~/.config/...` edits the repo. Commit and push to sync to other machines.

## Notes

- nvm is loaded in `.zshrc` (not `.zprofile`): tmux panes start non-login shells, so `.zprofile` alone left `claude` off the PATH.
- Ghostty starts tmux directly (`command = ... tmux new-session -A -s main`). The path assumes Apple Silicon Homebrew (`/opt/homebrew`).
- tmux prefix is backtick (`` ` ``), set in `tmux/tmux-private.conf`.
