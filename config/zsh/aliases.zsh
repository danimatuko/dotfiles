# --------------------------------------
# Aliases
# --------------------------------------

# General
alias c='clear'
alias rm='rm -i'
command -v nvim >/dev/null && alias nv='nvim'
alias oc='opencode'

# Directories
alias dots='cd "$(realpath ~/.config/zsh/../..)" && nvim'
alias hypr='cd ~/.config/hypr && nvim'

# eza
if command -v eza >/dev/null; then
    alias ls='eza --group-directories-first --icons=auto'
    alias ll='eza -l'
    alias la='eza -a'
    alias lla='eza -la'
    alias lt='eza --tree'
fi

# Git
alias lg='lazygit'
alias gs='git status'

# Neovim variants
command -v nvim >/dev/null && alias lazyvim='nvim'
alias nvchad='NVIM_APPNAME=nvim-chad nvim'

# Better cat
command -v bat >/dev/null && alias cat='bat --style=numbers --color=always'
