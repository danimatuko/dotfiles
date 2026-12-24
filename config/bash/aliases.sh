#!/bin/bash

alias c='clear'
alias rm='rm -i'
command -v nvim >/dev/null && alias vim='nvim'
command -v nvim >/dev/null && alias nv='nvim'
alias oc='opencode'
alias dots='cd "$(realpath ~/.config/bash/../..)" && nvim'
alias hypr='cd ~/.config/hypr && nvim'
if command -v eza >/dev/null; then
    alias ls='eza --group-directories-first --icons=auto'
    alias ll='eza -l'
    alias la='eza -a'
    alias lla='eza -la'
    alias lt='eza --tree'
fi
command -v nvim >/dev/null && alias lazyvim='nvim'
command -v bat >/dev/null && alias cat='bat --style=numbers --color=always'
alias lg='lazygit'
alias gs='git status'
