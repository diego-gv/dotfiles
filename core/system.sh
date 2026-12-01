#!/usr/bin/env bash
# Shared platform checks and privileged command execution. Import only.
# Requires core/common.sh; does not change shell options or traps.

require_supported_platform() {
  local ID VERSION_ID

  require_commands dpkg

  if [[ ! -r /etc/os-release ]]; then
    exit_with_error 4 'cannot identify the operating system'
  fi

  # This file is supplied by the target operating system.
  # shellcheck disable=SC1091
  source /etc/os-release

  if [[ "${ID:-}" != ubuntu || "${VERSION_ID:-}" != 26.04 ]]; then
    exit_with_error 4 'Ubuntu 26.04 is required'
  fi

  if [[ "$(dpkg --print-architecture)" != amd64 ]]; then
    exit_with_error 4 'the amd64 architecture is required'
  fi
}

run_as_root() {
  if (( EUID == 0 )); then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo -n -- "$@"
  else
    exit_with_error 4 'administrator privileges are required'
  fi
}
