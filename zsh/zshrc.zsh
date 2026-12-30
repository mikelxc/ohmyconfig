# Interactive zsh. Sourced from ~/.zshrc, which stays a local file so installers
# can append to it without touching this repository.

[[ -o interactive ]] || return 0

# --- helpers -----------------------------------------------------------------
_omc_cache="${XDG_CACHE_HOME:-$HOME/.cache}/ohmyconfig"
[[ -d $_omc_cache ]] || mkdir -p "$_omc_cache"

# Source the output of `cmd args…`, regenerated only when the binary changes.
_omc_init() {
  local bin=${commands[$1]:-}
  [[ -n $bin ]] || return 1
  local real=${bin:A}
  local file="$_omc_cache/${1}${real//\//%}.zsh"
  if [[ ! -s $file || $real -nt $file ]]; then
    "$@" >| "$file" 2>/dev/null || { rm -f "$file"; return 1 }
  fi
  source "$file"
}

# Source the first readable file.
_omc_source() {
  local f
  for f in "$@"; do [[ -r $f ]] && { source "$f"; return 0 }; done
  return 1
}

# --- options and history -----------------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt EXTENDED_HISTORY SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_VERIFY HIST_REDUCE_BLANKS HIST_FCNTL_LOCK
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT EXTENDED_GLOB INTERACTIVE_COMMENTS NO_BEEP NO_FLOW_CONTROL
WORDCHARS='*?_-.[]~&;!#$%^(){}<>'

# --- completion --------------------------------------------------------------
fpath=(
  /opt/homebrew/share/zsh-completions(N-/)
  /opt/homebrew/share/zsh/site-functions(N-/)
  $HOME/.grok/completions/zsh(N-/)
  $fpath
)
autoload -Uz compinit
_omc_dump="$_omc_cache/zcompdump-$ZSH_VERSION"
# Full scan once a day, trusted cache otherwise.
if [[ -n $_omc_dump(#qN.mh-24) ]]; then compinit -C -d "$_omc_dump"; else compinit -i -d "$_omc_dump"; touch "$_omc_dump"; fi

zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' menu no
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$_omc_cache/zcompcache"
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:git-checkout:*' sort false
if (( $+commands[eza] )); then
  zstyle ':fzf-tab:complete:(cd|z|j):*' fzf-preview 'eza -1 --color=always --icons=auto $realpath'
fi
zstyle ':fzf-tab:*' switch-group '<' '>'

# --- keys --------------------------------------------------------------------
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
bindkey '^[[A' up-line-or-beginning-search '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search '^[OB' down-line-or-beginning-search
bindkey '^X^E' edit-command-line
bindkey '^[[1;3D' backward-word '^[[1;3C' forward-word
bindkey '^[[1;5D' backward-word '^[[1;5C' forward-word
bindkey '^[[H' beginning-of-line '^[[F' end-of-line '^[[3~' delete-char

# --- agents and signing ------------------------------------------------------
export GPG_TTY=$TTY
# SSH keys come from gpg-agent where it is set up for that. A forwarded agent wins.
if [[ -z $SSH_CONNECTION ]] && (( $+commands[gpgconf] )) \
  && grep -qs '^enable-ssh-support' "$HOME/.gnupg/gpg-agent.conf"; then
  unset SSH_AGENT_PID
  export SSH_AUTH_SOCK="$HOME/.gnupg/S.gpg-agent.ssh"
  gpg-connect-agent updatestartuptty /bye &>/dev/null
fi

# --- tools -------------------------------------------------------------------
export FZF_DEFAULT_OPTS="--height=60% --layout=reverse --border=rounded --info=inline-right \
--color=fg:#d8dee9,bg:-1,hl:#88c0d0,fg+:#eceff4,bg+:#3b4252,hl+:#8fbcbb \
--color=info:#81a1c1,prompt:#81a1c1,pointer:#bf616a,marker:#a3be8c,spinner:#b48ead,header:#4c566a,border:#4c566a"
if (( $+commands[fd] )); then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
fi
if (( $+commands[bat] )); then
  export BAT_THEME=Nord
  export MANPAGER="sh -c 'col -bx | bat -l man -p'" MANROFFOPT=-c
  export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
fi

# mise puts the project's node, python, … first in PATH.
_omc_init mise activate zsh
_omc_init direnv hook zsh
if [[ -o zle && -t 0 ]]; then
  _omc_init fzf --zsh
  # After compinit, before the plugins that wrap widgets.
  _omc_source /opt/homebrew/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh \
    /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh
  # Ctrl-R searches atuin; the up arrow stays plain prefix search.
  _omc_init atuin init zsh --disable-up-arrow
fi
_omc_init zoxide init zsh && alias j=z ji=zi
[[ $TERM != dumb ]] && _omc_init starship init zsh --print-full-init

# yazi: leave the shell in the directory you quit from.
if (( $+commands[yazi] )); then
  y() {
    local tmp cwd
    tmp=$(mktemp -t yazi-cwd.XXXXXX)
    command yazi "$@" --cwd-file="$tmp"
    cwd=$(<"$tmp")
    [[ -n $cwd && $cwd != "$PWD" ]] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
  }
fi

# conda costs ~200 ms, so it loads on first use.
for _omc_conda in /opt/homebrew/Caskroom/miniforge/base "$HOME/miniforge3"; do
  if [[ -x $_omc_conda/bin/conda ]]; then
    export OMC_CONDA=$_omc_conda
    conda() { unfunction conda; eval "$("$OMC_CONDA/bin/conda" shell.zsh hook)"; conda "$@" }
    break
  fi
done

# --- aliases -----------------------------------------------------------------
if (( $+commands[eza] )); then
  alias ls='eza --group-directories-first --icons=auto'
  alias l='eza -1a --icons=auto'
  alias ll='eza -lh --group-directories-first --icons=auto --git'
  alias la='ll -a'
  alias lt='eza --tree --level=2 --icons=auto'
fi
(( $+commands[bat] )) && alias cat='bat --paging=never --style=plain'
(( $+commands[lazygit] )) && alias lg=lazygit
alias vi=nvim vim=nvim
alias g=git gs='git status -sb' gd='git diff' gl='git log --oneline --graph --decorate -20'
alias cp='cp -i' mv='mv -i' rm='rm -i' mkdir='mkdir -p'
alias ..='cd ..' ...='cd ../..' ....='cd ../../..' d='dirs -v'
alias df='df -h' du='du -h' py=python3
mkcd() { mkdir -p -- "$1" && builtin cd -- "$1" }
if [[ $OSTYPE == darwin* ]]; then
  alias o=open pbc=pbcopy pbp=pbpaste
  alias show_files='defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder'
  alias hide_files='defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder'
fi

# --- plugins that wrap the line editor, last ---------------------------------
if [[ -o zle && -t 0 ]]; then
  ZSH_AUTOSUGGEST_STRATEGY=(history completion)
  ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40
  _omc_source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
  ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)
  _omc_source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
    /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
unset _omc_conda _omc_dump
