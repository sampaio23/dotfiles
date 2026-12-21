#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'

# xbps aliases
alias xinstall='sudo xbps-install -Su'
alias xquery='xbps-query -Rs'

export EDITOR=nvim

eval "$(starship init bash)"
