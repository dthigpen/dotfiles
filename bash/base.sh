#!/usr/bin/env bash
# Base configuration that all should inherit (source) from
# Source in order of dependency

# Environment: PATH, history settings
source "$HOME/dotfiles/bash/base/env.sh"

# Aliases (shared)
source "$HOME/dotfiles/bash/base/aliases.sh"

# Prompt (git prompt and fzf)
source "$HOME/dotfiles/bash/prompt.sh"