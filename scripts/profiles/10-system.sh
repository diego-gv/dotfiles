#!/usr/bin/env bash
# Presenta y ejecuta el perfil system desde el instalador.
# Delega la instalación y la configuración al componente Timeshift.
# Interfaz interna: 10-system.sh ACCIÓN [MODO_NO_INTERACTIVO].
# shellcheck source-path=SCRIPTDIR
set -Eeuo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
readonly REPO_DIR

# shellcheck source=../../core/ui.sh
source "$REPO_DIR/core/ui.sh"
# shellcheck source=../../core/common.sh
source "$REPO_DIR/core/common.sh"

CORE_SCRIPT_NAME='system'
trap 'report_error "$LINENO"' ERR
trap 'exit 130' INT
trap 'exit 143' TERM

main() {
  local non_interactive="${2:-true}"
  local timeshift="$REPO_DIR/scripts/components/timeshift.sh"

  case "${1:-}" in
    info) printf '%s\n' 'system - System administration and protection' ;;
    install)
      print_message title 'System' 1
      run_component "$timeshift" install "$non_interactive"
      ;;
    configure)
      printf '\n'
      print_message title 'System' 1
      if "$non_interactive"; then
        print_message info 'system: snapshot configuration skipped in non-interactive mode.' 1
      else
        run_component "$timeshift" configure
      fi
      ;;
    verify) run_component "$timeshift" verify ;;
    finish) ;;
    update|uninstall) exit_with_error 2 "action is not implemented: $1" ;;
    *) exit_with_error 2 'missing or unknown profile action' ;;
  esac
}

main "$@"
