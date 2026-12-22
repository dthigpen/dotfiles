#!/usr/bin/env bash
# Top-level dotfiles installer
#
# Usage:
#   ./install.sh                         # Interactive menu
#   ./install.sh --dry-run               # Preview all changes
#   ./install.sh --force                 # Overwrite existing symlinks
#   ./install.sh --app <name>            # Install one app
#   ./install.sh --apps a b c            # Install specific apps
#   ./install.sh --all [--force]         # Install all apps

set -euo pipefail

DRY_RUN=0
FORCE=0
TARGET_APPS=()
AUTO_APPS=()

# Parse arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    --all)
      shift
      TARGET_APPS=("${APPS[@]}")
      ;;
    --app)
      if [[ -z "${2:-}" || "${2}" == --* ]]; then
        echo "Error: --app requires an argument" >&2
        exit 1
      fi
      AUTO_APPS+=("$2")
      shift 2
      ;;
    --apps)
      shift
      while [[ $# -gt 0 && "${1}" != --* ]]; do
        AUTO_APPS+=("$1")
        shift
      done
      ;;
    *)
      echo "Unknown option: $1" >&2
      echo "Usage: $0 [--dry-run] [--force] [--all] [--app <name>] [--apps <names...>]" >&2
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"

# Load machine configuration
load_machine_config() {
  local machine_file="${SCRIPT_DIR}/etc/machine.conf"
  if [[ -f "$machine_file" ]]; then
    # shellcheck source=/dev/null
    source "$machine_file"
  fi
  export MACHINE_TYPE="${MACHINE_TYPE:-$HOSTNAME}"
}

# Discover all apps: any subdirectory containing an install.sh
discover_apps() {
  APPS=()
  local dir app_name
  for dir in "${SCRIPT_DIR}"/*/; do
    app_name="$(basename "$dir")"
    if [[ -f "${dir}install.sh" ]]; then
      APPS+=("$app_name")
    fi
  done
  # Sort alphabetically
  if [[ ${#APPS[@]} -gt 0 ]]; then
    IFS=$'\n' sorted=($(printf '%s\n' "${APPS[@]}" | sort)); unset IFS
    APPS=("${sorted[@]}")
  fi
}

# Install a single file symlink (idempotent)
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

# Install one app (runs its install.sh)
install_app() {
  local app_name="$1"
  local app_dir="${SCRIPT_DIR}/${app_name}"
  local install_script="${app_dir}/install.sh"

  echo ">>> Installing ${app_name} configs..."
  bash "$install_script"
  echo ""
}

# Interactive menu
interactive_menu() {
  echo "========================================="
  echo "  Dotfiles Installer"
  echo "  Machine: ${MACHINE_TYPE}"
  [[ $DRY_RUN -eq 1 ]] && echo "  Mode: DRY RUN"
  [[ $FORCE -eq 1 ]] && echo "  Mode: FORCE"
  echo "========================================="
  echo ""
  echo "Select which applications to install:"
  echo ""

  local i=1
  for app in "${APPS[@]}"; do
    printf "  %2d) %s\n" "$i" "$app"
    i=$((i + 1))
  done
  echo " 99) All"
  echo "   Q) Quit"
  echo ""

  local choice
  read -rp "Enter choice(s): " choice

  local lower
  lower="$(echo "$choice" | tr '[:upper:]' '[:lower:]')"

  if [[ "$lower" == "99" || "$lower" == "all" ]]; then
    TARGET_APPS=("${APPS[@]}")
    return
  fi
  if [[ "$lower" == "q" || "$lower" == "quit" ]]; then
    echo "Exiting."
    exit 0
  fi

  local selected=()
  for token in $choice; do
    if [[ "$token" =~ ^[0-9]+$ ]]; then
      local idx=$((token))
      if [[ $idx -ge 1 && $idx -le ${#APPS[@]} ]]; then
        selected+=("${APPS[$((idx - 1))]}")
      else
        echo "Warning: '$token' out of range, skipping"
      fi
    else
      echo "Warning: '$token' not a number, skipping"
    fi
  done

  TARGET_APPS=("${selected[@]}")
}

# Main execution
load_machine_config

# Export mode flags for child install scripts
export DRY_RUN FORCE

# Discover apps
discover_apps
if [[ ${#APPS[@]} -eq 0 ]]; then
  echo "Error: No applications found (no subdirectories with install.sh)" >&2
  exit 1
fi

# Determine selection
if [[ ${#AUTO_APPS[@]} -gt 0 ]]; then
  # Validate app names
  valid_apps=()
  for app in "${AUTO_APPS[@]}"; do
    found=0
    for known in "${APPS[@]}"; do
      if [[ "$app" == "$known" ]]; then
        found=1
        break
      fi
    done
    if [[ $found -eq 0 ]]; then
      echo "Warning: Unknown app '$app', skipping" >&2
    else
      valid_apps+=("$app")
    fi
  done
  TARGET_APPS=("${valid_apps[@]}")
elif [[ ${#AUTO_APPS[@]} -eq 0 && ${#TARGET_APPS[@]} -eq 0 && ! -t 0 ]]; then
  # Non-interactive (piped stdin) - default to all
  TARGET_APPS=("${APPS[@]}")
elif [[ ${#TARGET_APPS[@]} -eq 0 ]]; then
  interactive_menu
fi

if [[ ${#TARGET_APPS[@]} -eq 0 ]]; then
  echo "No applications selected. Exiting."
  exit 0
fi

echo ""
echo "Selected applications:"
for app in "${TARGET_APPS[@]}"; do
  echo "  - $app"
done
echo ""

for app in "${TARGET_APPS[@]}"; do
  install_app "$app"
done

echo "========================================="
echo "Installation complete!"
echo "========================================="