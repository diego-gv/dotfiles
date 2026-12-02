#!/usr/bin/env bash
# Instala una versión oficial fijada de Starship para Ubuntu 26.04 amd64.
# Requiere curl o wget, tar, sha256sum, coreutils y sudo autorizado o el usuario administrador.
# Verifica SHA-256 antes de extraer; solo instala /usr/local/bin/starship.
# Descarga y extrae en un directorio temporal que se elimina al salir.
# Enlaza la configuración del prompt con respaldo de la configuración anterior.
# Interfaz interna: starship.sh install|configure|verify.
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

CORE_SCRIPT_NAME='starship'
readonly STARSHIP_VERSION='1.27.0'
readonly STARSHIP_URL="https://github.com/starship/starship/releases/download/v$STARSHIP_VERSION/starship-x86_64-unknown-linux-musl.tar.gz"
readonly STARSHIP_SHA256='10c8eb4cb3b761d9bf59ea828444c2dab36c900b7d69a69e08814b286969df89'
readonly STARSHIP_DESTINATION='/usr/local/bin/starship'
STARSHIP_TEMP_DIR=''

cleanup() {
  if [[ -n "$STARSHIP_TEMP_DIR" ]]; then
    rm -rf -- "$STARSHIP_TEMP_DIR"
  fi
}

verify() {
  local version

  require_commands starship
  version="$(starship --version)"
  # Compara la línea de versión sin exigir una coincidencia exacta de la salida adicional.
  if [[ "${version%%$'\n'*}" != "starship $STARSHIP_VERSION" ]]; then
    exit_with_error 5 "expected Starship $STARSHIP_VERSION; the existing executable was preserved"
  fi
}

install_starship() {
  local archive

  if command -v starship >/dev/null; then
    return
  fi

  # -e no detecta enlaces simbólicos colgantes, que también deben bloquear la instalación.
  if [[ -e "$STARSHIP_DESTINATION" || -L "$STARSHIP_DESTINATION" ]]; then
    exit_with_error 5 "destination already exists: $STARSHIP_DESTINATION"
  fi

  case ":$PATH:" in
    *:/usr/local/bin:*)
      ;;
    *)
      exit_with_error 4 '/usr/local/bin must be in PATH'
      ;;
  esac

  require_commands mktemp sha256sum tar gzip install rm
  STARSHIP_TEMP_DIR="$(mktemp -d)"
  archive="$STARSHIP_TEMP_DIR/starship.tar.gz"

  if command -v curl >/dev/null; then
    run_command --indent curl --proto '=https' --proto-redir '=https' -fsSL "$STARSHIP_URL" -o "$archive"
  elif command -v wget >/dev/null; then
    run_command --indent wget --https-only -qO "$archive" "$STARSHIP_URL"
  else
    exit_with_error 4 'curl or wget is required to download Starship'
  fi

  # Fija la suma de comprobación del archivo para verificarlo sin ejecutar un instalador remoto mutable.
  if ! printf '%s  %s\n' "$STARSHIP_SHA256" "$archive" | sha256sum --check --status; then
    exit_with_error 5 'Starship archive checksum does not match; nothing was installed'
  fi

  run_command --indent tar -xzf "$archive" -C "$STARSHIP_TEMP_DIR" starship
  run_as_root install -m 755 -T "$STARSHIP_TEMP_DIR/starship" "$STARSHIP_DESTINATION"
}

configure() {
  initialize_resources
  manage_link starship "$REPO_DIR/config/starship/starship.toml" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/starship/starship.toml"
}

main() {
  case "${1:-}" in
    install)
      print_message subtitle 'Starship' 2
      install_starship
      verify
      print_message success "Version $STARSHIP_VERSION verified" 3
      ;;
    configure)
      print_message subtitle 'Starship' 2
      configure
      print_message success 'Starship configured' 3
      ;;
    verify)
      verify
      print_message success "Version $STARSHIP_VERSION verified" 3
      ;;
    update|uninstall)
      exit_with_error 2 "action is not implemented: $1"
      ;;
    *)
      exit_with_error 2 'missing or unknown action'
      ;;
  esac
}

trap 'report_error "$LINENO"' ERR
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

main "$@"
