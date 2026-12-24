#!/bin/bash

if declare -F __fzf_history >/dev/null; then bind -x '"\C-r": __fzf_history'; fi

