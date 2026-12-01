#!/usr/bin/env bash
# Instala Zsh desde APT de Ubuntu y verifica el paquete y el ejecutable.
# Requiere Ubuntu 26.04 amd64, APT/dpkg y el usuario administrador o sudo autorizado previamente.
# Configura ~/.zshrc con respaldo y establece Zsh como shell predeterminada.
# Interfaz interna: zsh.sh install|configure|verify.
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

package_is_installed() {
  local status

  # La ausencia de paquetes es normal; dpkg también puede conservar registros tras desinstalarlos.
  if ! status="$(dpkg-query --show --showformat='${db:Status-Status}' zsh 2>/dev/null)"; then
    return 1
  fi

  [[ "$status" == installed ]]
}

verify() {
  if ! package_is_installed; then
    exit_with_error 1 'the zsh package is not installed'
  fi

  require_commands zsh
  run_command zsh --version
}

install() {
  if package_is_installed; then
    print_message info 'Already installed' 3
  else
    require_commands apt-get
    print_message info 'Installing from APT…' 3
    run_as_root apt-get update
    run_as_root env DEBIAN_FRONTEND=noninteractive \
      apt-get install -y --no-install-recommends zsh
  fi

  verify
  print_message success 'Ready' 3
}

configure() {
  local shell_path account current_shell previous_file

  require_commands zsh chsh getent grep
  if [[ -n "${ZDOTDIR:-}" && "$ZDOTDIR" != "$HOME" ]]; then
    exit_with_error 4 'custom ZDOTDIR is not supported'
  fi
  shell_path="$(command -v zsh)"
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
  print_message success 'Zsh configured' 3
}

main() {
  if (( $# != 1 )) || ! contains_value "$1" install configure verify; then
    exit_with_error 2 'usage: zsh.sh install|configure|verify'
  fi

  require_supported_platform
  require_commands dpkg-query

  case "$1" in
    install)
      install
      ;;
    verify)
      verify
      ;;
    configure)
      configure
      ;;
  esac
}

main "$@"
