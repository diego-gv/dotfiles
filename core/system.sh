#!/usr/bin/env bash
# Operaciones de plataforma, privilegios e instalación de paquetes APT.
# Requiere core/common.sh. Importarlo no autoriza sudo ni registra manejadores.

CORE_SUDO_KEEPER_PID=''

require_supported_platform() {
  local ID VERSION_ID

  require_commands dpkg

  if [[ ! -r /etc/os-release ]]; then
    exit_with_error 4 'cannot identify the operating system'
  fi

  # Este archivo lo proporciona el sistema operativo de destino.
  # shellcheck disable=SC1091
  source /etc/os-release

  if [[ "${ID:-}" != ubuntu || "${VERSION_ID:-}" != 26.04 ]]; then
    exit_with_error 4 'Ubuntu 26.04 is required'
  fi

  if [[ "$(dpkg --print-architecture)" != amd64 ]]; then
    exit_with_error 4 'the amd64 architecture is required'
  fi
}

check_installation_environment() {
  local name

  require_supported_platform
  require_commands git
  for name in XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME; do
    case "${!name:-}" in
      ''|/*) ;;
      *) exit_with_error 4 "$name must be absolute" ;;
    esac
  done
}

run_as_root() {
  if (( EUID == 0 )); then
    run_command --indent "$@"
  else
    run_command --indent sudo -n -- "$@"
  fi
}

apt_package_is_installed() {
  local status

  # dpkg puede conservar registros de paquetes desinstalados.
  if ! status="$(dpkg-query --show --showformat='${db:Status-Status}' -- "$1" 2>/dev/null)"; then
    return 1
  fi
  [[ "$status" == installed ]]
}

install_apt_packages() {
  local package
  local missing=()

  for package in "$@"; do
    if ! apt_package_is_installed "$package"; then
      missing+=("$package")
    fi
  done

  if (( ${#missing[@]} == 0 )); then
    print_message info 'All APT packages are already installed' 3
    return
  fi

  print_message info "Installing from APT: ${missing[*]}" 3
  run_as_root apt-get update
  run_as_root env DEBIAN_FRONTEND=noninteractive \
    apt-get install -y --no-install-recommends -- "${missing[@]}"

  for package in "${missing[@]}"; do
    if ! apt_package_is_installed "$package"; then
      exit_with_error 1 "APT package verification failed: $package"
    fi
  done
}

authorize_sudo() {
  local non_interactive="$1"

  if (( EUID == 0 )); then
    return
  fi

  require_commands sudo

  if "$non_interactive"; then
    if ! sudo -n -v; then
      exit_with_error 4 'sudo must already be authorized'
    fi
  elif ! sudo -n -v 2>/dev/null; then
    if ! sudo -v; then
      exit_with_error 4 'administrator authorization failed'
    fi
  fi

  # El perfil inicia una renovación por fase; la tarea nunca pregunta.
  (
    while sleep 30; do
      if ! sudo -n -v; then
        exit
      fi
    done
  ) &
  CORE_SUDO_KEEPER_PID=$!
}

stop_sudo_keepalive() {
  if [[ -z "$CORE_SUDO_KEEPER_PID" ]]; then
    return 0
  fi

  # La tarea puede haberse detenido ya al caducar la autorización.
  kill "$CORE_SUDO_KEEPER_PID" 2>/dev/null || :
  wait "$CORE_SUDO_KEEPER_PID" 2>/dev/null || :
  CORE_SUDO_KEEPER_PID=''
}
