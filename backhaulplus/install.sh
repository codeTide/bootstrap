#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
BOOTSTRAP_DIR=$(cd -- "$SCRIPT_DIR/.." && pwd)

# A raw.githubusercontent.com process-substitution download has no repository
# checkout beside it. Fetch this public bootstrap repository first, then rerun
# the same installer from that checkout so the shared libraries are available.
if [[ ! -f $BOOTSTRAP_DIR/lib/terminal.sh ||
      ! -f $BOOTSTRAP_DIR/lib/system.sh ||
      ! -f $BOOTSTRAP_DIR/lib/github.sh ]]; then
  readonly BOOTSTRAP_REPOSITORY_URL=https://github.com/codeTide/bootstrap.git
  BOOTSTRAP_WORK_DIR=''

  cleanup_bootstrap_work_dir() {
    if [[ -n $BOOTSTRAP_WORK_DIR ]]; then
      rm -rf -- "$BOOTSTRAP_WORK_DIR"
    fi
  }

  trap cleanup_bootstrap_work_dir EXIT
  trap 'exit 129' HUP
  trap 'exit 130' INT
  trap 'exit 143' TERM

  for required_command in git mktemp rm bash; do
    if ! command -v "$required_command" >/dev/null 2>&1; then
      printf '[ERROR] Required command not found: %s\n' "$required_command" >&2
      exit 1
    fi
  done

  BOOTSTRAP_WORK_DIR=$(mktemp -d /tmp/codetide-bootstrap-XXXXXX)
  readonly BOOTSTRAP_CHECKOUT_DIR=$BOOTSTRAP_WORK_DIR/bootstrap

  printf '[INFO] Downloading the codeTide bootstrap repository.\n' >&2
  GIT_TERMINAL_PROMPT=0 GIT_ASKPASS= \
    git -c credential.helper= clone --depth 1 \
      "$BOOTSTRAP_REPOSITORY_URL" "$BOOTSTRAP_CHECKOUT_DIR"

  bash "$BOOTSTRAP_CHECKOUT_DIR/backhaulplus/install.sh" "$@"
  exit $?
fi

# shellcheck source=../lib/terminal.sh
source "$BOOTSTRAP_DIR/lib/terminal.sh"
# shellcheck source=../lib/system.sh
source "$BOOTSTRAP_DIR/lib/system.sh"
# shellcheck source=../lib/github.sh
source "$BOOTSTRAP_DIR/lib/github.sh"

readonly BHP_REPOSITORY_URL=${BHP_REPOSITORY_URL:-https://github.com/codeTide/BackhaulPlus.git}
readonly BHP_CHECKOUT_DIR=${BHP_CHECKOUT_DIR:-/opt/BackhaulPlus}
readonly BHP_INSTALL_SCRIPT=${BHP_INSTALL_SCRIPT:-scripts/install.sh}
readonly BHP_INSTALLER_PATH="$BHP_CHECKOUT_DIR/$BHP_INSTALL_SCRIPT"

trap github_forget_credentials EXIT

validate_bootstrap_environment
github_authenticate_if_needed "$BHP_REPOSITORY_URL"
github_checkout "$BHP_REPOSITORY_URL" "$BHP_CHECKOUT_DIR"

if [[ ! -f $BHP_INSTALLER_PATH ]]; then
  error "BackhaulPlus installer not found: $BHP_INSTALLER_PATH"
  exit 1
fi

info 'Starting the BackhaulPlus installer.'
(
  cd "$BHP_CHECKOUT_DIR"
  bash "$BHP_INSTALL_SCRIPT"
)
success 'BackhaulPlus installation completed.'
