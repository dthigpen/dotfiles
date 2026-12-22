#!/usr/bin/env bash
# pi dotfiles installer

source "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/lib/common.sh"

CONFIG_DIR="$HOME/.pi/agent"
TARGETS=("settings.json" "keybindings.json" "models.json" "mcp.json")

link_files_into "$CONFIG_DIR" "${TARGETS[@]}"