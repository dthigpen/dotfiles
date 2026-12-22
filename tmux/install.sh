#!/usr/bin/env bash
# Tmux dotfiles installer

source "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/lib/common.sh"

CONFIG_DIR="$HOME"
TARGETS=(".tmux.conf")

link_files_into "$CONFIG_DIR" "${TARGETS[@]}"