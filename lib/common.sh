#!/usr/bin/env bash
# Common helpers for dotfiles install scripts
# Source this file from an app's install.sh:
#   source "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/../.." >/dev/null && pwd)/lib/common.sh"
#
# Provides:
#   DOTFILES_DIR       - absolute path to the dotfiles repo
#   SCRIPT_DIR         - absolute path to the app's install.sh directory
#   link_file <src> <dst>   - idempotent symlink (respects DRY_RUN/FORCE)
#   link_files_into <dir> <files...> - link multiple files into a directory

# Resolve dotfiles root (two levels up from lib/)
DOTFILES_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)"

# Resolve the app's install.sh directory (the script that sourced this)
SCRIPT_DIR="$(cd -P "$(dirname "${BASH_SOURCE[1]}")" >/dev/null 2>&1 && pwd)"

# Install a single symlink idempotently.
# Honors DRY_RUN (preview only) and FORCE (overwrite existing).
link_file() {
  local src="$1"
  local dst="$2"

  if [[ ! -e "$src" ]]; then
    echo "  [ERROR] Source not found: $src" >&2
    return 1
  fi

  local src_abs dst_abs
  src_abs="$(readlink -f "$src" 2>/dev/null || echo "$src")"
  dst_abs="$(readlink -f "$dst" 2>/dev/null || echo "")"

  # Already correctly linked?
  if [[ -L "$dst" ]] && [[ "$dst_abs" == "$src_abs" ]]; then
    echo "  [OK] Already linked: $dst"
    return 0
  fi

  # Target exists (file, dir, or stale symlink)?
  if [[ -e "$dst" ]] || [[ -L "$dst" ]]; then
    if [[ "${FORCE:-0}" -ne 1 ]]; then
      echo "  [SKIP] $dst exists (use --force to overwrite)"
      return 0
    fi
    if [[ "${DRY_RUN:-0}" -eq 1 ]]; then
      echo "  [dry-run] would remove: $dst"
    else
      rm -f "$dst"
      echo "  [remove] $dst"
    fi
  fi

  if [[ "${DRY_RUN:-0}" -eq 1 ]]; then
    echo "  [dry-run] would ln -sfn $src $dst"
  else
    mkdir -p "$(dirname "$dst")"
    ln -sfn "$src" "$dst"
    echo "  [LINK] $dst -> $src"
  fi
}

# Link every file listed in $@ into directory $CONFIG_TARGET_DIR
# Example: link_files_into "$HOME/.config/micro" settings.json bindings.json
link_files_into() {
  local dir="$1"; shift
  local f
  for f in "$@"; do
    link_file "${SCRIPT_DIR}/${f}" "${dir}/${f}"
  done
}