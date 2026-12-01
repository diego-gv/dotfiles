#!/usr/bin/env bash
# Standalone entry point for Ubuntu 26.04 amd64. Download and run as your user.
# Requires Bash, APT/dpkg, sudo and an HTTPS downloader for the initial download.
# Installs missing Git/certificates, clones a release and opens the installer.
# Options: --repo-dir PATH, --help. Existing destinations are refused.
set -Eeuo pipefail

readonly BOOTSTRAP_RELEASE='v0.1.0'
readonly BOOTSTRAP_REPOSITORY='https://github.com/diego-gv/dotfiles.git'

BOOTSTRAP_DESTINATION="$HOME/.dotfiles"
BOOTSTRAP_KEEPER_PID=''

# This script cannot import core/: it must work before the clone exists.
fail() {
  printf 'bootstrap: %s\n' "$2" >&2
  exit "$1"
}

usage() {
  cat <<'HELP'
Usage: bash bootstrap.sh [options]

  --repo-dir PATH    Use a new destination instead of ~/.dotfiles.
  --help             Show this help.

Profile selection and installation options belong to install.sh.
HELP
}

parse_arguments() {
  while (( $# > 0 )); do
    case "$1" in
      --repo-dir)
        if (( $# < 2 )) || [[ -z "$2" ]]; then
          fail 2 '--repo-dir requires a path'
        fi
        BOOTSTRAP_DESTINATION="$2"
        shift
        ;;
      --help)
        usage
        exit 0
        ;;
      *)
        fail 2 "unsupported option: $1 (use install.sh for profile selection)"
        ;;
    esac
    shift
  done
}

check_preconditions() {
  local ID VERSION_ID

  if [[ -e "$BOOTSTRAP_DESTINATION" || -L "$BOOTSTRAP_DESTINATION" ]]; then
    fail 5 "destination already exists: $BOOTSTRAP_DESTINATION"
  fi

  if (( EUID == 0 )); then
    fail 4 'run bootstrap as your user, without sudo'
  fi

  if [[ ! -r /etc/os-release ]]; then
    fail 4 'cannot identify the platform'
  fi

  # The operating system supplies this file, not the downloaded repository.
  # shellcheck disable=SC1091
  source /etc/os-release

  if [[ "${ID:-}" != ubuntu || "${VERSION_ID:-}" != 26.04 ]]; then
    fail 4 'Ubuntu 26.04 is required'
  fi

  if [[ "$(dpkg --print-architecture)" != amd64 ]]; then
    fail 4 'the amd64 architecture is required'
  fi

  if ! command -v sudo >/dev/null; then
    fail 4 'sudo is required'
  fi
}

authorize_sudo() {
  if ! sudo -v; then
    fail 4 'administrator authorization failed'
  fi

  # Refresh authorization during the download without asking again.
  (
    while sleep 30; do
      if ! sudo -n -v; then
        exit
      fi
    done
  ) &
  BOOTSTRAP_KEEPER_PID=$!
}

stop_sudo_keepalive() {
  if [[ -z "$BOOTSTRAP_KEEPER_PID" ]]; then
    return 0
  fi

  # The task may already have stopped after authorization expired.
  kill "$BOOTSTRAP_KEEPER_PID" 2>/dev/null || :
  wait "$BOOTSTRAP_KEEPER_PID" 2>/dev/null || :
  BOOTSTRAP_KEEPER_PID=''
}

prepare_git() {
  local package
  local status
  local missing_packages=()

  for package in git ca-certificates; do
    # An absent package is expected on a clean machine, not a fatal query error.
    if ! status="$(dpkg-query -W -f='${db:Status-Status}' "$package" 2>/dev/null)"; then
      status=''
    fi

    if [[ "$status" != installed ]]; then
      missing_packages+=("$package")
    fi
  done

  if (( ${#missing_packages[@]} > 0 )); then
    sudo -n apt-get update
    sudo -n env DEBIAN_FRONTEND=noninteractive \
      apt-get install -y --no-install-recommends "${missing_packages[@]}"
  fi

  if ! command -v git >/dev/null; then
    fail 4 'Git is unavailable after preparation'
  fi
}

clone_release() {
  # Claim a new directory first. Never reuse a destination another process made.
  if ! mkdir -- "$BOOTSTRAP_DESTINATION"; then
    fail 5 "cannot create destination: $BOOTSTRAP_DESTINATION"
  fi

  git clone --branch "$BOOTSTRAP_RELEASE" --single-branch \
    -- "$BOOTSTRAP_REPOSITORY" "$BOOTSTRAP_DESTINATION"
  git -C "$BOOTSTRAP_DESTINATION" switch -c main
}

main() {
  parse_arguments "$@"

  check_preconditions
  authorize_sudo
  prepare_git
  clone_release

  # The installer manages its own authorization after the plan is confirmed.
  stop_sudo_keepalive
  bash "$BOOTSTRAP_DESTINATION/install.sh" || fail "$?" 'installer failed'
}

trap 'fail 1 "operation failed at line $LINENO"' ERR
trap stop_sudo_keepalive EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

main "$@"
