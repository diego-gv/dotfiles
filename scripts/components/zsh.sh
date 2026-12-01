#!/usr/bin/env bash
# Install Zsh from Ubuntu APT and verify the package and executable.
# Requires Ubuntu 26.04 amd64, APT/dpkg and root or previously authorized sudo.
# Does not change the default shell or create user configuration files.
# Internal interface: zsh.sh install|verify.
# shellcheck source-path=SCRIPTDIR
set -Eeuo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
readonly REPO_DIR

# shellcheck source=../../core/ui.sh
source "$REPO_DIR/core/ui.sh"
# shellcheck source=../../core/common.sh
source "$REPO_DIR/core/common.sh"
# shellcheck source=../../core/system.sh
source "$REPO_DIR/core/system.sh"

CORE_SCRIPT_NAME='zsh'
trap 'report_error "$LINENO"' ERR

package_is_installed() {
  local status

  if ! status="$(dpkg-query --show --showformat='${db:Status-Status}' zsh 2>/dev/null)"; then
    return 1
  fi

  [[ "$status" == installed ]]
}

verify() {
  if ! package_is_installed; then
    exit_with_error 1 'the zsh package is not installed'
  fi

  require_commands zsh
  run_command zsh --version
}

install() {
  if package_is_installed; then
    print_message info 'Already installed' 3
  else
    require_commands apt-get
    print_message info 'Installing from APT…' 3
    run_as_root apt-get update
    run_as_root env DEBIAN_FRONTEND=noninteractive \
      apt-get install -y --no-install-recommends zsh
  fi

  verify
  print_message success 'Ready' 3
}

main() {
  if (( $# != 1 )) || ! contains_value "$1" install verify; then
    exit_with_error 2 'usage: zsh.sh install|verify'
  fi

  require_supported_platform
  require_commands dpkg-query

  case "$1" in
    install)
      install
      ;;
    verify)
      verify
      ;;
  esac
}

main "$@"
