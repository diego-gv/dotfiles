#!/usr/bin/env bash
# Configura ~/.zshrc con respaldo y establece Zsh como shell predeterminada.
# El instalador comprueba la plataforma. Requiere Zsh y privilegios autorizados.
# Interfaz interna: zsh.sh configure.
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
# shellcheck source=../../core/resources.sh
source "$REPO_DIR/core/resources.sh"

CORE_SCRIPT_NAME='zsh'
trap 'report_error "$LINENO"' ERR

configure() {
  local shell_path account current_shell previous_file

  require_commands chsh grep
  if [[ -n "${ZDOTDIR:-}" && "$ZDOTDIR" != "$HOME" ]]; then
    exit_with_error 4 'custom ZDOTDIR is not supported'
  fi
  shell_path="$(command -v zsh)" || exit_with_error 4 'required command is unavailable: zsh'
  if ! grep -Fxq -- "$shell_path" /etc/shells; then
    exit_with_error 4 'Zsh must be listed in /etc/shells'
  fi
  initialize_resources
  manage_link zshrc "$REPO_DIR/config/zsh/zshrc" "$HOME/.zshrc"

  account="$(getent passwd "$EUID")"
  current_shell="${account##*:}"
  previous_file="$CORE_STATE_DIR/shell-before"
  if [[ "$current_shell" != "$shell_path" ]]; then
    if [[ -e "$previous_file" ]]; then
      if [[ "$(<"$previous_file")" != "$current_shell" ]]; then
        exit_with_error 5 'default shell changed since its backup was recorded'
      fi
    else
      printf '%s\n' "$current_shell" > "$previous_file"
    fi
    run_as_root chsh -s "$shell_path" "${account%%:*}"
    account="$(getent passwd "$EUID")"
    if [[ "${account##*:}" != "$shell_path" ]]; then
      exit_with_error 1 'default shell verification failed'
    fi
  fi
}

main() {
  case "${1:-}" in
    install)
      # El lote APT del perfil instala Zsh.
      ;;
    configure)
      print_message subtitle 'Zsh' 2
      configure
      print_message success 'Zsh configured' 3
      ;;
    verify|update|uninstall)
      exit_with_error 2 "action is not implemented: $1"
      ;;
    *)
      exit_with_error 2 'missing or unknown action'
      ;;
  esac
}

main "$@"
