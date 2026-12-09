#!/usr/bin/env bash
# Diagnósticos, comprobaciones y descargas compartidas. Solo para importar.
# Quien importa el módulo define CORE_SCRIPT_NAME para identificar sus errores.
# Requiere core/ui.sh para presentar los mensajes.

exit_with_error() {
  local exit_code="$1"
  local message="$2"

  print_message error "${CORE_SCRIPT_NAME:-dotfiles}: $message"
  exit "$exit_code"
}

report_error() {
  exit_with_error 1 "operation failed at line $1"
}

require_commands() {
  local command_name

  for command_name in "$@"; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
      exit_with_error 4 "required command is unavailable: $command_name"
    fi
  done
}

# Recibe la ruta explícita del script, la acción y sus argumentos.
run_component() {
  local script="$1" component="${1##*/}"
  shift

  bash "$script" "$@" ||
    exit_with_error "$?" "component ${component%.sh} failed during $1"
}

download_verified() {
  local url="$1" destination="$2" checksum="$3"

  if command -v curl >/dev/null; then
    run_command --indent curl --proto '=https' --proto-redir '=https' -fsSL "$url" -o "$destination"
  elif command -v wget >/dev/null; then
    run_command --indent wget --https-only -qO "$destination" "$url"
  else
    exit_with_error 4 'curl or wget is required to download files'
  fi

  if ! printf '%s  %s\n' "$checksum" "$destination" | sha256sum --check --status; then
    exit_with_error 5 "download checksum does not match: ${destination##*/}"
  fi
}
