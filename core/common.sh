#!/usr/bin/env bash
# Diagnósticos y comprobaciones de valores y comandos compartidos. Solo para importar; sin manejadores ni opciones de Bash.
# Quien importa el módulo define CORE_SCRIPT_NAME para identificar sus errores.
# Requiere core/ui.sh para presentar los mensajes.

exit_with_error() {
  local exit_code="$1"
  local message="$2"

  print_message error "${CORE_SCRIPT_NAME:-dotfiles}: $message"
  exit "$exit_code"
}

report_error() {
  local line_number="$1"

  exit_with_error 1 "operation failed at line $line_number"
}

require_commands() {
  local command_name

  for command_name in "$@"; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
      exit_with_error 4 "required command is unavailable: $command_name"
    fi
  done
}

contains_value() {
  local expected="$1"
  local value
  shift

  for value in "$@"; do
    if [[ "$value" == "$expected" ]]; then
      return 0
    fi
  done

  return 1
}
