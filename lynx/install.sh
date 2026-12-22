#!/usr/bin/env bash
# lynx dotfiles installer

source "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/lib/common.sh"

SRC="${SCRIPT_DIR}/.lynxrc"
TARGET="$HOME/.lynxrc"

link_file "$SRC" "$TARGET"