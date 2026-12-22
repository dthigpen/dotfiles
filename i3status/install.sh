#!/usr/bin/env bash
# i3status dotfiles installer

source "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/lib/common.sh"

CONFIG_DIR="$HOME/.config/i3status"
TARGETS=("config")

link_files_into "$CONFIG_DIR" "${TARGETS[@]}"