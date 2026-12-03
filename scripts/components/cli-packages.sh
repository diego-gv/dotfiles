#!/usr/bin/env bash
# Instala en conjunto los paquetes APT del perfil terminal y enlaza su configuración.
# Requiere APT/dpkg y privilegios autorizados para instalar.
# Interfaz interna: cli-packages.sh install|configure.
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

CORE_SCRIPT_NAME='cli-packages'
trap 'report_error "$LINENO"' ERR

# El nombre de un ejecutable puede diferir del de su paquete.
readonly TERMINAL_APT_PACKAGES=(bat btop eza fastfetch fzf vim zsh)
readonly TERMINAL_APT_COMMANDS=(batcat btop eza fastfetch fzf vim zsh)

install_terminal_packages() {
  require_commands apt-get dpkg-query
  install_apt_packages "${TERMINAL_APT_PACKAGES[@]}"
  require_commands "${TERMINAL_APT_COMMANDS[@]}"
}

main() {
  case "${1:-}" in
    install)
      print_message subtitle 'APT packages' 2
      install_terminal_packages
      print_message success 'Ready' 3
      ;;
    configure)
      local config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"

      print_message subtitle 'bat' 2
      initialize_resources
      manage_link bat "$REPO_DIR/config/bat/config" "$config_dir/bat/config"
      print_message success 'bat configured' 3

      print_message subtitle 'Fastfetch' 2
      manage_link fastfetch "$REPO_DIR/config/fastfetch/config.jsonc" "$config_dir/fastfetch/config.jsonc"
      print_message success 'Fastfetch configured' 3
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
