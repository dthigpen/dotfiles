#!/usr/bin/env bash
# debian-laptop specific overrides

# Editor: VS Code (with --wait for git integration)
export EDITOR="code"
export GIT_EDITOR="code --wait"

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"