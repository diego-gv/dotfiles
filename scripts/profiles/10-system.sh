#!/usr/bin/env bash
# Presenta y ejecuta el perfil system desde el instalador.
# Autoriza sudo para la instalación de Timeshift cuando hace falta.
# Interfaz interna: 10-system.sh ACCIÓN [MODO_NO_INTERACTIVO].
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

CORE_SCRIPT_NAME='system'
trap 'report_error "$LINENO"' ERR
trap stop_sudo_keepalive EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

run_timeshift() {
  local action="$1"

  bash "$REPO_DIR/scripts/components/timeshift.sh" "$action" ||
    exit_with_error "$?" "component timeshift failed during $action"
}

install_system() {
  local non_interactive="$1"

  if ! apt_package_is_installed timeshift; then
    authorize_sudo "$non_interactive"
  fi
  run_timeshift install
}

configure_system() {
  local non_interactive="$1"

  if "$non_interactive"; then
    print_message info 'system: snapshot configuration skipped in non-interactive mode.' 1
    return
  fi
  run_timeshift configure
}

main() {
  local non_interactive="${2:-true}"

  case "${1:-}" in
    info) printf '%s\n' 'system - System administration and protection' ;;
    install)
      print_message title 'System' 1
      install_system "$non_interactive"
      ;;
    configure)
      printf '\n'
      print_message title 'System' 1
      configure_system "$non_interactive"
      ;;
    verify) run_timeshift verify ;;
    finish) ;;
    update|uninstall) exit_with_error 2 "action is not implemented: $1" ;;
    *) exit_with_error 2 'missing or unknown profile action' ;;
  esac
}

main "$@"
