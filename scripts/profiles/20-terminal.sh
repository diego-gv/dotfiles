#!/usr/bin/env bash
# Presenta y ejecuta el perfil terminal desde el instalador.
# Autoriza sudo durante la instalación y la configuración de la shell.
# Interfaz interna: 20-terminal.sh ACCIÓN [MODO_NO_INTERACTIVO].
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

CORE_SCRIPT_NAME='terminal'
trap 'report_error "$LINENO"' ERR
trap stop_sudo_keepalive EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

readonly TERMINAL_COMPONENTS=(cli-packages zsh starship antidote)
readonly TERMINAL_COMPONENT_DIR="$REPO_DIR/scripts/components"

run_phase() {
  local action="$1" non_interactive="$2"
  local component

  authorize_sudo "$non_interactive"
  for component in "${TERMINAL_COMPONENTS[@]}"; do
    run_component "$TERMINAL_COMPONENT_DIR/$component.sh" "$action"
  done
}

finish() {
  local non_interactive="$1"

  if "$non_interactive"; then
    print_message info 'Open a new Zsh session to use the configured environment.'
    return
  fi

  print_message info 'Opening the configured Zsh environment. Use exit to return to the previous shell.'
  SHELL="$(command -v zsh)"
  export SHELL
  exec "$SHELL" -i
}

main() {
  local non_interactive="${2:-true}"

  case "${1:-}" in
    info) printf '%s\n' 'terminal - Shell, prompt and command-line tools' ;;
    install|configure)
      if [[ "$1" == configure ]]; then
        printf '\n'
      fi
      print_message title 'Terminal' 1
      run_phase "$1" "$non_interactive"
      ;;
    verify) run_component "$TERMINAL_COMPONENT_DIR/starship.sh" verify ;;
    update|uninstall) exit_with_error 2 "action is not implemented: $1" ;;
    finish)
      print_section 'Finalization'
      printf '\n'
      finish "$non_interactive"
      ;;
    *) exit_with_error 2 'missing or unknown profile action' ;;
  esac
}

main "$@"
