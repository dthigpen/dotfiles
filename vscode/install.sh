#!/usr/bin/env bash
# VSCode dotfiles installer

source "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/lib/common.sh"

CONFIG_DIR="$HOME/.config/Code/User"
mkdir -p "$CONFIG_DIR"
TARGETS=("keybindings.json" "snippets")

# settings.json is optional - create a default one if it doesn't exist
if [[ ! -f "$CONFIG_DIR/settings.json" ]]; then
  echo "  [INFO] No settings.json found; leaving VSCode's own in place"
fi

link_files_into "$CONFIG_DIR" "${TARGETS[@]}"