#!/usr/bin/env bash
# Operaciones de plataforma y privilegios compartidas por el instalador y los componentes.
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

run_as_root() {
  if (( EUID == 0 )); then
    run_command "$@"
  else
    require_commands sudo
    run_command sudo -n -- "$@"
  fi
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

  # Varios perfiles pueden solicitar autorización; comparten una única tarea de renovación activa.
  if [[ -n "$CORE_SUDO_KEEPER_PID" ]] && kill -0 "$CORE_SUDO_KEEPER_PID" 2>/dev/null; then
    return
  fi

  # Renueva la autorización durante instalaciones largas; esta tarea nunca pregunta.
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
