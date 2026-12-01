#!/usr/bin/env bash
# Shared diagnostics and command checks. Import only; no traps or shell options.
# Callers set CORE_SCRIPT_NAME to identify their errors.

exit_with_error() {
  local exit_code="$1"
  local message="$2"

  printf '%s: %s\n' "${CORE_SCRIPT_NAME:-dotfiles}" "$message" >&2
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
