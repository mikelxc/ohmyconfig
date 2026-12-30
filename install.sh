#!/usr/bin/env bash
# Link this repository's configuration into the home directory.
#   install.sh             macOS (zsh)
#   install.sh --packages  also install the Brewfile
#   install.sh --keep-env  leave ~/.zshenv, ~/.zprofile and the runtimes alone (servers)
# On Omarchy it adds to the stock bash and Neovim setup instead of replacing it.
# Anything replaced is moved to ~/.local/state/ohmyconfig/backup-<time>.
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
backup="$HOME/.local/state/ohmyconfig/backup-$(date +%Y%m%d-%H%M%S)"
packages=0 keep_env=0
for arg in "$@"; do
  case $arg in
    --packages) packages=1 ;;
    --keep-env) keep_env=1 ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done

set_aside() { # path
  [[ -e $1 || -L $1 ]] || return 0
  local to="$backup/${1#"$HOME"/}"
  mkdir -p "$(dirname "$to")"
  mv "$1" "$to"
  echo "backed up ${1/#$HOME/\~}"
}

link() { # repo path, home path
  local from="$repo/$1" to="$HOME/$2"
  [[ -L $to && $(readlink "$to") == "$from" ]] && return 0
  set_aside "$to"
  mkdir -p "$(dirname "$to")"
  ln -s "$from" "$to"
  echo "linked ~/$2"
}

# Startup files stay local, because installers append to them. They only source the repo.
stub() { # home path, line to have
  local to="$HOME/$1"
  if [[ -f $to ]] && grep -qF "$2" "$to"; then return 0; fi
  set_aside "$to"
  printf '# Shared setup. Add machine-specific lines below.\n%s\n' "$2" >"$to"
  echo "wrote ~/$1"
}

include_git() {
  touch "$HOME/.gitconfig"
  git config --file "$HOME/.gitconfig" --get-all include.path 2>/dev/null | grep -qxF "$repo/git/config" ||
    git config --file "$HOME/.gitconfig" --add include.path "$repo/git/config"
}

if [[ -d /usr/share/omarchy ]]; then
  line="source \"$repo/bash/omarchy.bash\""
  grep -qF "$line" "$HOME/.bashrc" || printf '\n%s\n' "$line" >>"$HOME/.bashrc"
  # Omarchy's theme switching lives in its own Neovim files, so only add to them.
  link nvim/lua/config/keymaps.lua .config/nvim/lua/config/keymaps.lua
  link nvim/lua/config/autocmds.lua .config/nvim/lua/config/autocmds.lua
  link nvim/lua/plugins/ohmyconfig.lua .config/nvim/lua/plugins/ohmyconfig.lua
  link nvim/lazyvim.json .config/nvim/lazyvim.json
  if command -v delta >/dev/null; then include_git; else echo "delta missing: skipped the git include"; fi
  exit 0
fi

if ((packages)); then brew bundle --file="$repo/Brewfile" --no-upgrade; fi

if ((!keep_env)); then
  stub .zshenv "source \"$repo/zsh/env.zsh\""
  stub .zprofile "source \"$repo/zsh/env.zsh\""
  link mise/config.toml .config/mise/config.toml
fi
stub .zshrc "source \"$repo/zsh/zshrc.zsh\""
link nvim .config/nvim
link starship/starship.toml .config/starship.toml
link tmux/tmux.conf .config/tmux/tmux.conf
link ghostty/config .config/ghostty/config
link atuin/config.toml .config/atuin/config.toml
include_git
if [[ -d $backup ]]; then echo "backup: $backup"; fi
