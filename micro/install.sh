#!/usr/bin/env bash
# micro dotfiles installer

source "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/lib/common.sh"

CONFIG_DIR="$HOME/.config/micro"
TARGETS=("settings.json" "bindings.json")

link_files_into "$CONFIG_DIR" "${TARGETS[@]}"