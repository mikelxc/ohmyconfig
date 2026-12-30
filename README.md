# ohmyconfig

My command-line environment for macOS (zsh) and Omarchy (bash), with one Neovim setup for both.

```sh
git clone https://github.com/mikelxc/ohmyconfig ~/ohmyconfig
~/ohmyconfig/install.sh --packages
```

Anything `install.sh` replaces is moved to `~/.local/state/ohmyconfig/backup-<time>`.

| Job | Tool | Replaces |
| --- | --- | --- |
| Shell | plain zsh, plugins from Homebrew | prezto |
| Prompt | [starship](https://starship.rs) | powerlevel10k |
| Jump to a directory | [zoxide](https://github.com/ajeetdsouza/zoxide): `z`, `j`, `zi` | fasd, autojump |
| History search | [atuin](https://atuin.sh) on Ctrl-R, local only | zsh history search |
| Fuzzy finding | fzf (Ctrl-T, Alt-C) and fzf-tab on Tab | zsh menu |
| Node and other runtimes | [mise](https://mise.jdx.dev), reads `.nvmrc` | nvm |
| Python tools | uv | pip, conda for most uses |
| `ls`, `cat`, `find`, `grep`, `du`, `top` | eza, bat, fd, ripgrep, dust, btop | |
| Git | delta, lazygit (`lg`), difftastic (`git dft`) | |
| Editor | Neovim with [LazyVim](https://www.lazyvim.org) | hand-written packer/dein/coc setup |

## Layout

- `zsh/env.zsh`: PATH and environment for every shell. `zsh/zshrc.zsh`: interactive setup.
- `nvim/`: linked to `~/.config/nvim`. Languages are listed in `lazyvim.json`.
- `starship/`, `tmux/`, `ghostty/`, `atuin/`, `mise/`: linked into `~/.config`.
- `git/config`: shared defaults, included from `~/.gitconfig`.
- `bash/omarchy.bash`: small additions to Omarchy's own bash setup.
- `ssh/config`: keepalives, included from `~/.ssh/config`. Hosts and keys stay local.
- `claude/statusline.sh`: Claude Code status line with model, branch, context used and cost.
- `herdr/`, `lazygit/`: linked where the tool is used.
- `karabiner/`: Caps Lock as Control, app shortcuts, left Option for Chinese input. Copied to a new
  Mac only; after changing rules, copy `~/.config/karabiner/karabiner.json` back here.
- `macOS/defaults.sh`, `macOS/Brewfile`: system preferences and apps for a new Mac, run by hand.

`~/.zshenv`, `~/.zprofile`, `~/.zshrc` and `~/.gitconfig` are ordinary local files that load the
shared ones. Machine-specific settings, identity and lines added by installers belong there.

On Omarchy, `install.sh` adds the shared keys, languages and options to the stock Neovim config,
so theme switching keeps working. Packages stay with `omarchy update`.

## Neovim keys

Space is the leader; press it and wait for the menu. On top of LazyVim's defaults:

| Key | Action |
| --- | --- |
| `\` | Reveal the file in the explorer |
| `<leader>ff`, `<leader>fg`, `<leader>fb`, `<leader>fh` | Find files, grep, buffers, help |
| `<leader>ac`, `<leader>as` | Toggle Claude Code, send the selection |
| `J`, `K` in visual mode | Move the selected lines |
| `<C-s>`, `:W` | Save, save with sudo |
| `<leader>Q` | Quit all |

## Updating

`brew upgrade`, `mise upgrade`, and `:Lazy sync` in Neovim. Commit `nvim/lazy-lock.json` afterwards.
