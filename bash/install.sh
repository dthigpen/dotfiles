#!/usr/bin/env bash
# Bash dotfiles installer

source "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/lib/common.sh"

CONFIG_DIR="$HOME"
TARGETS=(".bashrc" ".bash_profile.sh")

link_files_into "$CONFIG_DIR" "${TARGETS[@]}"