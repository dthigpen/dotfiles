#!/usr/bin/env bash
# st (simple terminal) dotfiles installer
# Links config and patches into the st source directory

source "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/lib/common.sh"

CONFIG_DIR="$HOME/programs/st-0.9.3"
TARGETS=("config.h" "patches")

link_files_into "$CONFIG_DIR" "${TARGETS[@]}"