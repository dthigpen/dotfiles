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


# General Podman/Systemd shortcuts
alias k="podman"
alias k-logs="journalctl --user -f -u"         # e.g., k-logs healthchecks
alias k-sys-logs="sudo journalctl -f -u"       # e.g., k-sys-logs btrbk.service
alias k-ps="podman ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'"

# Quick-status helper function
kl() {
    echo "=== ACTIVE USER SERVICES ==="
    systemctl --user list-units "healthchecks*" --no-pager
    echo -e "\n=== CONTAINER STATUS ==="
    podman ps --format "table {{.Names}}\t{{.Status}}\t{{.Image}}"
}