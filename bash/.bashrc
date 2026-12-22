#!/usr/bin/env bash
# Bash entry point - ~/.bashrc
# Handles machine-specific configuration sourcing

# If not running interactively, don't do anything
[[ $- == *i* ]] || return

# Load machine configuration (sets MACHINE_TYPE)
MACHINE_CONF_FILE="${HOME}/dotfiles/etc/machine.conf"
if [[ -f "$MACHINE_CONF_FILE" ]]; then
  # shellcheck source=/dev/null
  source "$MACHINE_CONF_FILE"
fi

# Source base configuration (shared by all machines)
BASE_FILE="$HOME/dotfiles/bash/base.sh"
if [[ -f "$BASE_FILE" ]]; then
  # shellcheck source=/dev/null
  source "$BASE_FILE"
fi

# Source machine-specific overrides, if they exist
if [[ -n "${MACHINE_TYPE:-}" ]]; then
  OVERRIDE_FILE="$HOME/dotfiles/bash/${MACHINE_TYPE}/override.sh"
  if [[ -f "$OVERRIDE_FILE" ]]; then
    # shellcheck source=/dev/null
    source "$OVERRIDE_FILE"
    echo "Loaded ${MACHINE_TYPE} config" >&2
  fi
fi

# Fallback: try hostname-based override
if [[ -z "${MACHINE_TYPE:-}" ]] || [[ ! -f "$HOME/dotfiles/bash/${MACHINE_TYPE}/override.sh" ]]; then
  OVERRIDE_FILE="$HOME/dotfiles/bash/${HOSTNAME}/override.sh"
  if [[ -f "$OVERRIDE_FILE" ]]; then
    # shellcheck source=/dev/null
    source "$OVERRIDE_FILE"
    echo "Loaded ${HOSTNAME} config" >&2
  fi
fi