#!/usr/bin/env bash
# termux specific overrides
export EDITOR='micro'

# FZF configs in TERMUX
[[ $- == *i* ]] && source "$PREFIX/share/fzf/completion.bash" 2> /dev/null
source "$PREFIX/share/fzf/key-bindings.bash"

# Using fd instead of find for fzf
export FZF_DEFAULT_COMMAND='fd --type f'
export FZF_ALT_C_COMMAND="fd --type d"
export FZF_CTRL_T_COMMAND="fd --type f"

export PATH=~/.local/bin:"${PATH}"

alias cdp='cd ~/projects'
alias cdpp='cd ~/projects/python-projects'
