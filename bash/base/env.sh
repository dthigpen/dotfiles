#!/usr/bin/env bash

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth
# append to the history file, don't overwrite it
shopt -s histappend
# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=100000
HISTFILESIZE=2000000

# add ~/bin to path if not already there
[ ! -d "${HOME}/bin" ] && mkdir -p "${HOME}/bin"
[[ ":$PATH:" == *":${HOME}/bin:"* ]] || export PATH="${PATH}:${HOME}/bin"
# source whatever this is
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# add ~/.local/bin to path if not already there
[[ ! -d "$HOME/.local/bin" ]] && mkdir -p "$HOME/.local/bin"
[[ ":$PATH:" == *":${HOME}/.local/bin:"* ]] || export PATH="${PATH}:${HOME}/.local/bin"

export PHONE_CLIP_FILE=~/syncthing/notes/phone_clipboard.txt
export COMPUTER_CLIP_FILE=~/syncthing/notes/computer_clipboard.txt
