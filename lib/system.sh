#!/usr/bin/env bash

require_root() {
  if (( EUID != 0 )); then
    error 'This installer must be run as root.'
    return 1
  fi
}

require_commands() {
  local command missing=0
  for command in "$@"; do
    if ! command -v "$command" >/dev/null 2>&1; then
      error "Required command not found: $command"
      missing=1
    fi
  done
  (( missing == 0 ))
}

require_linux() {
  if [[ $(uname -s) != Linux ]]; then
    error 'This installer supports Linux only.'
    return 1
  fi
  if [[ ! -r /etc/os-release ]]; then
    error 'Unable to identify this Linux distribution (/etc/os-release is missing).'
    return 1
  fi
}

validate_bootstrap_environment() {
  require_root
  require_linux
  require_commands git mktemp chmod rm mkdir dirname
}
