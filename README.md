# dotfiles-setup

My macOS terminal setup: Ghostty + tmux (with TPM plugins) + zsh + nvm/Node + Claude Code.

| Path in repo | Installed to |
|---|---|
| `zsh/.zshenv`, `zsh/.zprofile`, `zsh/.zshrc` | `~/` |
| `ghostty/` | `~/.config/ghostty` (whole folder symlinked) |
| `nvim/` | `~/.config/nvim` (whole folder symlinked; Neovim 0.12+, plugins via `vim.pack`) |
| `tmux/*.conf` | `~/.config/tmux/` (each file symlinked; `plugins/` is managed by TPM) |
| `lazygit/config.yml` | `~/Library/Application Support/lazygit/config.yml` (Neovim's Snacks lazygit adds its own theme/editor settings on top) |
| `git/ignore` | `~/.config/git/ignore` (global gitignore) |
| `Brewfile` | Ghostty, PlemolJP Nerd Font, tmux, fzf, jq, git, Neovim, ripgrep, fd, lazygit, tree-sitter-cli, php + composer (for phpactor) |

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
- tmux tab names come from `@tab_label` in `tmux/statusline.conf`: an icon for the running program (nvim, claude, git, node, python) plus the folder. For Neovim the folder is read from its window title, so `vim.opt.title = true` in `nvim/` must stay on.
- Neovim installs its plugins on first launch, and Mason installs LSPs/formatters in the background (needs Node from nvm). The first start takes a minute.
- tmux prefix is backtick (`` ` ``), set in `tmux/tmux-private.conf`.
