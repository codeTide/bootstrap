#!/usr/bin/env bash

# Terminal output primitives shared by all bootstrap entry points.

if [[ -t 2 && ${NO_COLOR:-} == "" ]]; then
  _TERM_BLUE=$'\033[0;34m'
  _TERM_GREEN=$'\033[0;32m'
  _TERM_YELLOW=$'\033[0;33m'
  _TERM_RED=$'\033[0;31m'
  _TERM_RESET=$'\033[0m'
else
  _TERM_BLUE=''
  _TERM_GREEN=''
  _TERM_YELLOW=''
  _TERM_RED=''
  _TERM_RESET=''
fi

info() { printf '%s[INFO]%s %s\n' "$_TERM_BLUE" "$_TERM_RESET" "$*" >&2; }
success() { printf '%s[OK]%s %s\n' "$_TERM_GREEN" "$_TERM_RESET" "$*" >&2; }
warn() { printf '%s[WARN]%s %s\n' "$_TERM_YELLOW" "$_TERM_RESET" "$*" >&2; }
error() { printf '%s[ERROR]%s %s\n' "$_TERM_RED" "$_TERM_RESET" "$*" >&2; }

# ask_yes_no QUESTION [default]. The default is "no" unless explicitly "yes".
ask_yes_no() {
  local question=$1 default=${2:-no} answer prompt
  if [[ $default == yes ]]; then
    prompt='[Y/n]'
  else
    prompt='[y/N]'
  fi

  while true; do
    printf '%s %s ' "$question" "$prompt" >&2
    if ! IFS= read -r answer; then
      return 1
    fi
    [[ -n $answer ]] || answer=$default
    case ${answer,,} in
      y|yes) return 0 ;;
      n|no) return 1 ;;
      *) warn 'Please answer yes or no.' ;;
    esac
  done
}
