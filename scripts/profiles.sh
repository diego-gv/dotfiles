#!/usr/bin/env bash
# Profile names and ordered component lists. Import only; no installation here.
# profile_components sets PROFILE_COMPONENTS for the requested profile.

# Public data consumed by the installer. Bash arrays cannot be exported.
# shellcheck disable=SC2034
readonly PROFILE_NAMES=(system terminal developer desktop agents)
PROFILE_COMPONENTS=()

profile_components() {
  PROFILE_COMPONENTS=()

  case "$1" in
    terminal)
      # Output array consumed by the installer.
      # shellcheck disable=SC2034
      PROFILE_COMPONENTS=(zsh starship)
      ;;
  esac
}
