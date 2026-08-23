#!/usr/bin/env bash

# Return success when a repository can be read without credentials. Git must not
# consult credential helpers or open an interactive prompt during this probe.
github_anonymous_accessible() {
  local repository_url=$1
  GIT_TERMINAL_PROMPT=0 GIT_ASKPASS= \
    git -c credential.helper= ls-remote "$repository_url" HEAD >/dev/null 2>&1
}

_github_askpass_create() {
  GITHUB_ASKPASS_FILE=$(mktemp)
  chmod 700 "$GITHUB_ASKPASS_FILE"
  cat >"$GITHUB_ASKPASS_FILE" <<'EOF'
#!/usr/bin/env bash
case "$1" in
  *Username*) printf '%s\n' 'x-access-token' ;;
  *) printf '%s\n' "$BHP_GITHUB_TOKEN" ;;
esac
EOF
}

github_forget_credentials() {
  if [[ -n ${GITHUB_ASKPASS_FILE:-} ]]; then
    rm -f "$GITHUB_ASKPASS_FILE"
    unset GITHUB_ASKPASS_FILE
  fi
  unset BHP_GITHUB_TOKEN
}

# Run git with an ephemeral askpass program. The clean repository URL remains
# suitable for origin, while the token exists only in this process environment.
github_git() {
  if [[ -z ${BHP_GITHUB_TOKEN:-} ]]; then
    GIT_TERMINAL_PROMPT=0 GIT_ASKPASS= git -c credential.helper= "$@"
    return
  fi
  [[ -n ${GITHUB_ASKPASS_FILE:-} ]] || _github_askpass_create
  GIT_TERMINAL_PROMPT=0 GIT_ASKPASS="$GITHUB_ASKPASS_FILE" \
    git -c credential.helper= "$@"
}

github_token_accessible() {
  local repository_url=$1
  github_git ls-remote "$repository_url" HEAD >/dev/null 2>&1
}

# Export BHP_GITHUB_TOKEN only if anonymous access fails and a supplied token is
# proven to grant repository access.
github_authenticate_if_needed() {
  local repository_url=$1 token
  if github_anonymous_accessible "$repository_url"; then
    info 'GitHub repository is publicly accessible; no token is required.'
    return 0
  fi

  warn 'Anonymous repository access failed. A GitHub token may be required.'
  while true; do
    printf 'GitHub token (input hidden): ' >&2
    if ! IFS= read -r -s token; then
      printf '\n' >&2
      error 'Unable to read a GitHub token.'
      return 1
    fi
    printf '\n' >&2
    if [[ -z $token ]]; then
      error 'The GitHub token cannot be empty.'
    else
      export BHP_GITHUB_TOKEN=$token
      if github_token_accessible "$repository_url"; then
        success 'GitHub token validated.'
        return 0
      fi
      unset BHP_GITHUB_TOKEN
      error 'GitHub token is invalid or does not have access to this repository.'
    fi
    if ! ask_yes_no 'Try another token?' yes; then
      return 1
    fi
  done
}

github_checkout() {
  local repository_url=$1 destination=$2 origin
  if [[ -d $destination/.git ]]; then
    origin=$(git -C "$destination" remote get-url origin)
    if [[ $origin != "$repository_url" ]]; then
      error "Existing checkout has an unexpected origin: $origin"
      return 1
    fi
    info "Updating existing checkout at $destination"
    github_git -C "$destination" pull --ff-only
  elif [[ -e $destination ]]; then
    error "Checkout destination exists but is not a Git repository: $destination"
    return 1
  else
    mkdir -p "$(dirname "$destination")"
    info "Cloning BackhaulPlus into $destination"
    github_git clone "$repository_url" "$destination"
  fi
}
