#!/usr/bin/env bash
# Termux dotfiles installer

source "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/lib/common.sh"

CONFIG_DIR="$HOME/.termux"
TARGETS=("termux.properties")

link_files_into "$CONFIG_DIR" "${TARGETS[@]}"