#!/usr/bin/env bash
# i3 dotfiles installer

source "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/lib/common.sh"

CONFIG_DIR="$HOME/.config/i3"
TARGETS=(
  "config"
)

for filename in "${TARGETS[@]}"; do
  SRC="${SCRIPT_DIR}/${filename}"
  TARGET="${CONFIG_DIR}/${filename}"
  link_file "$SRC" "$TARGET"
done