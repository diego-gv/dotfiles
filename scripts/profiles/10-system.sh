#!/usr/bin/env bash
# Perfil de administración y protección del sistema; todavía no modifica el sistema.
# Interfaz interna: 10-system.sh ACCIÓN [MODO_NO_INTERACTIVO].
# shellcheck source-path=SCRIPTDIR
set -Eeuo pipefail

# shellcheck source=../../core/ui.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/../../core/ui.sh"

main() {
  case "${1:-}" in
    info)
      printf '%s\n' 'system (no steps yet) - System administration and protection'
      ;;
    install)
      print_message title 'System' 1
      print_message info 'system: no steps implemented.' 1
      ;;
    configure|finish)
      ;;
    verify|update|uninstall)
      printf 'system: action is not implemented: %s\n' "$1" >&2
      return 2
      ;;
    *)
      printf '%s\n' 'system: missing or unknown profile action' >&2
      return 2
      ;;
  esac
}

main "$@"
