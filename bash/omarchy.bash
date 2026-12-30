# Added to Omarchy's own bash setup, which already brings starship, zoxide, mise
# and fzf. Sourced at the end of ~/.bashrc.
[[ $- == *i* ]] || return 0

HISTSIZE=100000
HISTFILESIZE=200000
HISTCONTROL=ignoreboth
shopt -s histappend

alias j=z ji=zi
alias l='eza -1a --icons=auto'
alias ll='eza -lh --group-directories-first --icons=auto --git'
alias la='ll -a'
alias lg=lazygit
alias vi=nvim vim=nvim
alias gs='git status -sb' gd='git diff' gl='git log --oneline --graph --decorate -20'
mkcd() { mkdir -p -- "$1" && builtin cd -- "$1"; }
