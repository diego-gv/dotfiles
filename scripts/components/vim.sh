#!/usr/bin/env bash
# Instala Vim desde APT de Ubuntu y verifica el paquete y el ejecutable.
# Requiere Ubuntu 26.04 amd64, APT/dpkg y el usuario administrador o sudo autorizado previamente.
# Utiliza la configuración del sistema; no crea ni modifica archivos vimrc del usuario.
# Interfaz interna: vim.sh install|verify.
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

CORE_SCRIPT_NAME='vim'
trap 'report_error "$LINENO"' ERR

package_is_installed() {
  local status

  # dpkg puede conservar registros de paquetes desinstalados.
  if ! status="$(dpkg-query --show --showformat='${db:Status-Status}' vim 2>/dev/null)"; then
    return 1
  fi
  [[ "$status" == installed ]]
}

verify() {
  local version

  if ! package_is_installed; then
    exit_with_error 1 'the vim package is not installed'
  fi
  require_commands vim
  version="$(vim --version)"
  print_message success "${version%%$'\n'*}" 3
}

install() {
  if package_is_installed; then
    print_message info 'Already installed' 3
  else
    require_commands apt-get
    print_message info 'Installing from APT…' 3
    run_as_root apt-get update
    run_as_root env DEBIAN_FRONTEND=noninteractive \
      apt-get install -y --no-install-recommends vim
  fi
  verify
  print_message success 'Ready' 3
}

main() {
  if (( $# != 1 )) || ! contains_value "$1" install verify; then
    exit_with_error 2 'usage: vim.sh install|verify'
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
  esac
}

main "$@"
