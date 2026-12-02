#!/usr/bin/env bash
# Perfil de herramientas y configuración de agentes; todavía no modifica el sistema.
# Interfaz interna: 50-agents.sh ACCIÓN [MODO_NO_INTERACTIVO].
# shellcheck source-path=SCRIPTDIR
set -Eeuo pipefail

# shellcheck source=../../core/ui.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/../../core/ui.sh"

main() {
  case "${1:-}" in
    info)
      printf '%s\n' 'agents (no steps yet) - Agent tools and configuration'
      ;;
    install)
      print_message title 'Agents' 1
      print_message info 'agents: no steps implemented.' 1
      ;;
    configure|finish)
      ;;
    verify|update|uninstall)
      printf 'agents: action is not implemented: %s\n' "$1" >&2
      return 2
      ;;
    *)
      printf '%s\n' 'agents: missing or unknown profile action' >&2
      return 2
      ;;
  esac
}

main "$@"
