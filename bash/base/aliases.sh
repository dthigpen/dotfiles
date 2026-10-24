#!/usr/bin/env bash

# Additional alias definitions.
if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

function msg {
  echo >&2 -e "${1-}"
}

function activate {
  for d in env venv .venv
  do
    local path="${d}/bin/activate"
    if [[ -f "${path}" ]]
    then
      source "${path}"
      return
    fi
  done
  msg 'Error could not find python venv dir to activate'
  return 1
}

# some more ls aliases
alias ..='cd ..'
alias ...='cd ../..'
alias rm='rm -i'
alias ls='ls --color=auto'
alias ll='ls -alF'
alias la='ls --color=auto -A'
alias grep='grep --color=auto'
alias reload="source ~/.bashrc"
alias open="xdg-open"
alias gs="git status -s"
alias gss="git status"
alias trash="gio trash"
alias xclip="xclip -selection c"
alias python="python3"
alias py="python3"

function search {
	lynx "https://lite.duckduckgo.com/lite/?q=${1?Must enter a query to search}"
}


function text() {
    # Usage: text +11234567890 "Your message here"
    adb shell service call isms 5 i32 0 s16 "com.android.mms" s16 "$1" s16 "null" s16 "'$2'" s16 "null" s16 "null"
    echo "[+] Message sent to $1"
}

# ==============================================================================
# K8s-Inspired Podman & Systemd Aliases
# ==============================================================================

# Quick Podman shorthand
alias k="podman"
alias k-ps="podman ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'"
alias k-images="podman images"

# Stream logs instantly (User-level containers like healthchecks)
# Usage: k-logs healthchecks
alias k-logs="journalctl --user -f -u"

# Stream system-level logs (like btrbk or ufw)
# Usage: k-sys-logs btrbk.service
alias k-sys-logs="sudo journalctl -f -u"

# Quick service lifecycle management (user scope)
alias k-start="systemctl --user start"
alias k-stop="systemctl --user stop"
alias k-restart="systemctl --user restart"
alias k-reload="systemctl --user daemon-reload"

# Combined Status Inspector Function
# Usage: k-status healthchecks (or just k-status to see everything)
k-status() {
    local target="${1:-*}"
    echo "===================================================================="
    echo " SYSTEMD USER SERVICES ($target)"
    echo "===================================================================="
    systemctl --user list-units "*${target}*" --no-pager
    
    echo -e "\n===================================================================="
    echo " PODMAN CONTAINERS ($target)"
    echo "===================================================================="
    podman ps -a --filter "name=${target}" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
}