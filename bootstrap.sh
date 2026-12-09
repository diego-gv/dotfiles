#!/usr/bin/env bash
# Punto de entrada autónomo para Ubuntu 26.04 amd64. Descargar y ejecutar con tu usuario.
# Requiere Bash, APT/dpkg, sudo y un descargador HTTPS para la descarga inicial.
# Instala Git y certificados si faltan, clona una versión publicada y abre el instalador.
# Opciones: --repo-dir RUTA, --help. Rechaza destinos existentes.
set -Eeuo pipefail

readonly BOOTSTRAP_RELEASE='v0.1.0'
readonly BOOTSTRAP_REPOSITORY='https://github.com/diego-gv/dotfiles.git'

BOOTSTRAP_DESTINATION="$HOME/.dotfiles"
BOOTSTRAP_KEEPER_PID=''

# Este script no puede importar core/: debe funcionar antes de que exista el clon.
fail() {
  printf 'bootstrap: %s\n' "$2" >&2
  exit "$1"
}

usage() {
  cat <<'HELP'
Usage: bash bootstrap.sh [options]

  --repo-dir PATH    Use a new destination instead of ~/.dotfiles.
  --help             Show this help.

Profile selection and installation options belong to install.sh.
HELP
}

parse_arguments() {
  while (( $# > 0 )); do
    case "$1" in
      --repo-dir)
        if (( $# < 2 )) || [[ -z "$2" ]]; then
          fail 2 '--repo-dir requires a path'
        fi
        BOOTSTRAP_DESTINATION="$2"
        shift
        ;;
      --help)
        usage
        exit 0
        ;;
      *)
        fail 2 "unsupported option: $1 (use install.sh for profile selection)"
        ;;
    esac
    shift
  done
}

check_preconditions() {
  local destination="$1"
  local ID VERSION_ID

  if [[ -e "$destination" || -L "$destination" ]]; then
    fail 5 "destination already exists: $destination"
  fi

  if (( EUID == 0 )); then
    fail 4 'run bootstrap as your user, without sudo'
  fi

  if [[ ! -r /etc/os-release ]]; then
    fail 4 'cannot identify the platform'
  fi

  # Este archivo lo proporciona el sistema operativo, no el repositorio descargado.
  # shellcheck disable=SC1091
  source /etc/os-release

  if [[ "${ID:-}" != ubuntu || "${VERSION_ID:-}" != 26.04 ]]; then
    fail 4 'Ubuntu 26.04 is required'
  fi

  if [[ "$(dpkg --print-architecture)" != amd64 ]]; then
    fail 4 'the amd64 architecture is required'
  fi
}

authorize_sudo() {
  if ! command -v sudo >/dev/null; then
    fail 4 'sudo is required'
  fi
  if ! sudo -v; then
    fail 4 'administrator authorization failed'
  fi

  # Renueva la autorización durante la instalación de paquetes.
  (
    while sleep 30; do
      if ! sudo -n -v; then
        exit
      fi
    done
  ) &
  BOOTSTRAP_KEEPER_PID=$!
}

stop_sudo_keepalive() {
  if [[ -z "$BOOTSTRAP_KEEPER_PID" ]]; then
    return 0
  fi

  # La tarea puede haberse detenido ya al caducar la autorización.
  kill "$BOOTSTRAP_KEEPER_PID" 2>/dev/null || :
  wait "$BOOTSTRAP_KEEPER_PID" 2>/dev/null || :
  BOOTSTRAP_KEEPER_PID=''
}

prepare_git() {
  local package
  local status
  local missing_packages=()

  for package in git ca-certificates; do
    # La ausencia de un paquete es normal en un equipo nuevo; no es un error fatal de consulta.
    if status="$(dpkg-query -W -f='${db:Status-Status}' "$package" 2>/dev/null)" &&
       [[ "$status" == installed ]]; then
      continue
    fi
    missing_packages+=("$package")
  done

  if (( ${#missing_packages[@]} > 0 )); then
    authorize_sudo
    sudo -n apt-get update
    sudo -n env DEBIAN_FRONTEND=noninteractive \
      apt-get install -y --no-install-recommends "${missing_packages[@]}"
    stop_sudo_keepalive
  fi

  if ! command -v git >/dev/null; then
    fail 4 'Git is unavailable after preparation'
  fi
}

clone_release() {
  local destination="$1"

  # Crea primero un directorio nuevo. No reutiliza un destino creado por otro proceso.
  if ! mkdir -- "$destination"; then
    fail 5 "cannot create destination: $destination"
  fi

  # Conserva el clon parcial para inspeccionarlo si falla; aquí nunca se eliminan datos del usuario.
  git clone --branch "$BOOTSTRAP_RELEASE" --single-branch \
    -- "$BOOTSTRAP_REPOSITORY" "$destination"
  # Clonar una etiqueta deja HEAD separado; las actualizaciones requieren main en esa versión.
  git -C "$destination" switch -c main
}

main() {
  parse_arguments "$@"

  check_preconditions "$BOOTSTRAP_DESTINATION"
  prepare_git
  clone_release "$BOOTSTRAP_DESTINATION"
  bash "$BOOTSTRAP_DESTINATION/install.sh" || fail "$?" 'installer failed'
}

trap 'fail 1 "operation failed at line $LINENO"' ERR
trap stop_sudo_keepalive EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

main "$@"
