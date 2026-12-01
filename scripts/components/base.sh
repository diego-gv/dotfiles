#!/usr/bin/env bash
# =============================================================================
# Base system preparation
#
# Purpose: prepare a minimal Ubuntu system for later dotfiles installation.
# Dependencies: Ubuntu 26.04 amd64, APT, dpkg, and administrator privileges
# only when package metadata must be refreshed or packages installed.
# Runs without prompting; sudo must authorize the command non-interactively.
# Side effects: refreshes local APT package indexes and installs curl, wget and git
# if any package is absent. It does not configure these tools, modify user
# files, add repositories, or generate persistent project-managed state.
# Internal interface: install or verify; invoked by install.sh, never public.
# =============================================================================
# shellcheck source-path=SCRIPTDIR
set -Eeuo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
readonly REPO_DIR
# shellcheck source=../../core/common.sh
source "$REPO_DIR/core/common.sh"
# shellcheck source=../../core/system.sh
source "$REPO_DIR/core/system.sh"
CORE_SCRIPT_NAME='base'

readonly EXIT_OPERATIONAL=1
readonly EXIT_USAGE=2
readonly BASE_PACKAGES=(curl wget git)

trap 'report_error "$LINENO"' ERR

package_is_installed() {
  local package_name="$1"
  [[ "$(dpkg-query --showformat='${db:Status-Status}' --show "$package_name" 2>/dev/null)" == 'installed' ]]
}

verify() {
  local package_name

  require_commands dpkg
  require_commands dpkg-query
  require_supported_platform

  for package_name in "${BASE_PACKAGES[@]}"; do
    package_is_installed "$package_name" || \
      exit_with_error "$EXIT_OPERATIONAL" "the $package_name package is not installed"
    require_commands "$package_name"
  done
}

install() {
  local package_name
  local packages_to_install=()

  require_commands apt-get
  require_commands dpkg
  require_commands dpkg-query
  require_supported_platform

  # Refreshing indexes is deliberate: this is the base profile's only update.
  run_as_root apt-get update

  # Only absent packages are passed to APT, keeping repeated runs idempotent.
  for package_name in "${BASE_PACKAGES[@]}"; do
    if ! package_is_installed "$package_name"; then
      packages_to_install+=("$package_name")
    fi
  done

  if (( ${#packages_to_install[@]} > 0 )); then
    run_as_root env DEBIAN_FRONTEND=noninteractive apt-get install --yes "${packages_to_install[@]}"
  else
    printf '%s: curl, wget and git are already installed\n' "$CORE_SCRIPT_NAME"
  fi

  verify
}

main() {
  if (( $# != 1 )); then
    exit_with_error "$EXIT_USAGE" 'usage: base.sh <install|verify>'
  fi

  case "$1" in
    install) install ;;
    verify) verify ;;
    *) exit_with_error "$EXIT_USAGE" 'usage: base.sh <install|verify>' ;;
  esac
}

main "$@"
