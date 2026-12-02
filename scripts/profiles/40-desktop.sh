#!/usr/bin/env bash
# Perfil de aplicaciones y configuración gráfica; todavía no modifica el sistema.
# Interfaz interna: 40-desktop.sh ACCIÓN [MODO_NO_INTERACTIVO].
# shellcheck source-path=SCRIPTDIR
set -Eeuo pipefail

# shellcheck source=../../core/ui.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/../../core/ui.sh"

main() {
  case "${1:-}" in
    info)
      printf '%s\n' 'desktop (no steps yet) - Desktop applications and configuration'
      ;;
    install)
      print_message title 'Desktop' 1
      print_message info 'desktop: no steps implemented.' 1
      ;;
    configure|finish)
      ;;
    verify|update|uninstall)
      printf 'desktop: action is not implemented: %s\n' "$1" >&2
      return 2
      ;;
    *)
      printf '%s\n' 'desktop: missing or unknown profile action' >&2
      return 2
      ;;
  esac
}

main "$@"
