# Environment for every zsh, interactive or not. Sourced from ~/.zshenv, and again
# from ~/.zprofile because macOS path_helper reorders PATH in login shells.
# Keep it fast and silent. Machine-specific settings go in ~/.zshenv itself.

typeset -gU path fpath manpath

if [[ -x /opt/homebrew/bin/brew ]]; then
  export HOMEBREW_PREFIX=/opt/homebrew
  export HOMEBREW_CELLAR=/opt/homebrew/Cellar
  export HOMEBREW_REPOSITORY=/opt/homebrew
  [[ -d $HOME/Library/pnpm ]] && export PNPM_HOME="${PNPM_HOME:-$HOME/Library/pnpm}"
fi
export NARGO_HOME="${NARGO_HOME:-$HOME/.nargo}"

# (N-/) keeps only the directories that exist on this machine.
path=(
  $HOME/.local/bin(N-/)
  $HOME/.grok/bin(N-/)
  $HOME/.kimi-code/bin(N-/)
  $HOME/.antigravity/antigravity/bin(N-/)
  $HOME/.bb(N-/)
  $HOME/.codeium/windsurf/bin(N-/)
  $HOME/.bun/bin(N-/)
  ${PNPM_HOME:+$PNPM_HOME(N-/)}
  ${PNPM_HOME:+$PNPM_HOME/bin(N-/)}
  $HOME/.local/share/mise/shims(N-/)
  $HOME/.unity/bin(N-/)
  /opt/homebrew/opt/{openjdk,flex,bison}/bin(N-/)
  /opt/homebrew/{bin,sbin}(N-/)
  $path
  $HOME/.cargo/bin(N-/)
  $HOME/.orbstack/bin(N-/)
  $HOME/.foundry/bin(N-/)
  $HOME/.lmstudio/bin(N-/)
  $NARGO_HOME/bin(N-/)
)
export PATH

export EDITOR=nvim VISUAL=nvim PAGER=less
export LESS='-g -i -M -R -S -w -X -z-4'
export LANG="${LANG:-en_US.UTF-8}"
