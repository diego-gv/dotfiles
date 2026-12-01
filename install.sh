#!/usr/bin/env bash
# =============================================================================
# Dotfiles installer — public entry point
#
# Purpose: orchestrate the currently available installation profile.
# Dependencies: Bash, scripts/components/base.sh, and the target's APT tools.
# Side effects: delegates to the selected component; the base profile refreshes
# APT package indexes and may install curl, wget and git. It creates no files in the
# repository and generates no persistent installer state.
# Supported interface: --non-interactive --profile base --yes.
# =============================================================================
set -Eeuo pipefail

readonly INSTALLER_NAME='install'
readonly INSTALLER_VERSION='0.1.0'
readonly EXIT_USAGE=2

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
readonly SCRIPT_DIR

# shellcheck source=core/common.sh
source "$SCRIPT_DIR/core/common.sh"
CORE_SCRIPT_NAME="$INSTALLER_NAME"

trap 'report_error "$LINENO"' ERR

usage() {
  printf '%s\n' 'usage: install.sh --non-interactive --profile base --yes'
}

run_base_profile() {
  # Components run in their own Bash process so their shell options and errors
  # cannot alter the public installer process.
  bash "$SCRIPT_DIR/scripts/components/base.sh" install
}

main() {
  local non_interactive=false
  local confirmation=false
  local profile=''

  while (( $# > 0 )); do
    case "$1" in
      --non-interactive)
        non_interactive=true
        ;;
      --profile)
        (( $# >= 2 )) || exit_with_error "$EXIT_USAGE" '--profile requires a value'
        [[ "$2" == 'base' ]] || exit_with_error "$EXIT_USAGE" "unsupported profile: $2 (available: base)"
        profile="$2"
        shift
        ;;
      --yes)
        confirmation=true
        ;;
      --help)
        usage
        return
        ;;
      --version)
        printf '%s %s\n' "$INSTALLER_NAME" "$INSTALLER_VERSION"
        return
        ;;
      *)
        exit_with_error "$EXIT_USAGE" "unsupported option: $1"
        ;;
    esac
    shift
  done

  "$non_interactive" || exit_with_error "$EXIT_USAGE" 'interactive mode is not implemented yet'
  "$confirmation" || exit_with_error "$EXIT_USAGE" '--yes is required in non-interactive mode'
  [[ -n "$profile" ]] || exit_with_error "$EXIT_USAGE" '--profile is required'

  run_base_profile
}

main "$@"
