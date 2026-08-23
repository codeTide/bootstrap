#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
BOOTSTRAP_DIR=$(cd -- "$SCRIPT_DIR/.." && pwd)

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
