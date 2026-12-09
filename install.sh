#!/usr/bin/env bash
# Descubre perfiles, confirma la instalación y les delega sus fases.
# Requiere Bash y Git; el menú integrado necesita una terminal compatible con ANSI.
# Instala el perfil seleccionado o actualiza el clon.
# Consulta la interfaz admitida con --help.
set -Eeuo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
readonly REPO_DIR
readonly INSTALLER_VERSION='0.1.0'

# shellcheck source=core/ui.sh
source "$REPO_DIR/core/ui.sh"
# shellcheck source=core/common.sh
source "$REPO_DIR/core/common.sh"
# shellcheck source=core/system.sh
source "$REPO_DIR/core/system.sh"
# shellcheck source=core/resources.sh
source "$REPO_DIR/core/resources.sh"
CORE_SCRIPT_NAME='install'
INSTALLER_AVAILABLE_PROFILES=()
declare -A INSTALLER_PROFILE_SCRIPTS=()
INSTALLER_SELECTED_PROFILES=()
INSTALLER_NON_INTERACTIVE=false
INSTALLER_CONFIRMED=false
INSTALLER_UPDATE=false

trap 'report_error "$LINENO"' ERR
trap 'exit 130' INT
trap 'exit 143' TERM

usage() {
  cat <<'HELP'
Usage: bash install.sh [options]

  --profile NAME       Select a profile; may be repeated.
  --all                Select all available profiles.
  --non-interactive    Require explicit selection and --yes; never prompt.
  --yes                Confirm installation without prompting.
  --update             Update to the latest stable release; no installation.
  --help               Show this help.
  --version            Show the installer version.
HELP
}

discover_profiles() {
  local script name

  for script in "$REPO_DIR"/scripts/profiles/*.sh; do
    if [[ -f "$script" ]]; then
      name="${script##*/}"
      name="${name%.sh}"
      # Un prefijo de dos dígitos ordena el menú sin formar parte del identificador.
      name="${name#[0-9][0-9]-}"
      INSTALLER_AVAILABLE_PROFILES+=("$name")
      INSTALLER_PROFILE_SCRIPTS["$name"]="$script"
    fi
  done
}

add_profile() {
  local profile="$1" selected

  if [[ -z "$profile" || ! -v 'INSTALLER_PROFILE_SCRIPTS[$profile]' ]]; then
    exit_with_error 2 "unsupported profile: $profile (available: ${INSTALLER_AVAILABLE_PROFILES[*]})"
  fi

  for selected in "${INSTALLER_SELECTED_PROFILES[@]}"; do
    [[ "$selected" != "$profile" ]] || return 0
  done
  INSTALLER_SELECTED_PROFILES+=("$profile")
}

parse_arguments() {
  while (( $# > 0 )); do
    case "$1" in
      --profile)
        if (( $# < 2 )); then
          exit_with_error 2 '--profile requires a value'
        fi
        add_profile "$2"
        shift
        ;;
      --all)
        INSTALLER_SELECTED_PROFILES=("${INSTALLER_AVAILABLE_PROFILES[@]}")
        ;;
      --non-interactive)
        INSTALLER_NON_INTERACTIVE=true
        ;;
      --yes)
        INSTALLER_CONFIRMED=true
        ;;
      --update)
        INSTALLER_UPDATE=true
        ;;
      --help)
        usage
        exit 0
        ;;
      --version)
        printf 'install %s\n' "$INSTALLER_VERSION"
        exit 0
        ;;
      *)
        exit_with_error 2 "unsupported option: $1"
        ;;
    esac
    shift
  done
}

validate_options() {
  if "$INSTALLER_UPDATE"; then
    if (( ${#INSTALLER_SELECTED_PROFILES[@]} > 0 )) || "$INSTALLER_CONFIRMED" || "$INSTALLER_NON_INTERACTIVE"; then
      exit_with_error 2 '--update cannot be combined with installation options'
    fi
    return
  fi

  if "$INSTALLER_NON_INTERACTIVE"; then
    if (( ${#INSTALLER_SELECTED_PROFILES[@]} == 0 )) || ! "$INSTALLER_CONFIRMED"; then
      exit_with_error 2 'non-interactive installation requires a selection and --yes'
    fi
  elif [[ ! -t 0 || ! -t 1 ]]; then
    exit_with_error 4 'interactive installation requires a terminal'
  fi
}

run_profile() {
  local profile="$1" action="$2" non_interactive="$3"

  bash "${INSTALLER_PROFILE_SCRIPTS[$profile]}" "$action" "$non_interactive" ||
    exit_with_error "$?" "profile $profile failed during $action"
}

select_profiles() {
  local non_interactive="$1"
  local status=0
  local index
  local profile
  local options=() marked=()

  for profile in "${INSTALLER_AVAILABLE_PROFILES[@]}"; do
    options+=("$(run_profile "$profile" info "$non_interactive")")
  done

  printf '↑/↓: move | Space: toggle | ↵: continue | Esc/q: cancel\n\n'

  select_options marked "${options[@]}" || status=$?
  case "$status" in
    3)
      exit_with_error 3 'selection cancelled'
      ;;
    4)
      exit_with_error 4 'the menu requires an ANSI terminal; use --profile NAME to skip it'
      ;;
  esac

  if (( ${#marked[@]} == 0 )); then
    exit_with_error 2 'select at least one profile'
  fi

  printf '\n'
  for index in "${!marked[@]}"; do
    add_profile "${INSTALLER_AVAILABLE_PROFILES[index]}"
  done
}

confirm_installation() {
  local answer

  print_backup_notice
  printf '\n'

  if "$INSTALLER_CONFIRMED"; then
    return
  fi

  if ! read -r -p 'Continue? [y/N] ' answer || [[ "$answer" != y && "$answer" != Y ]]; then
    exit_with_error 3 'installation cancelled'
  fi
}

run_selected_profiles() {
  local action="$1" non_interactive="$2"
  local profile
  shift 2

  for profile in "$@"; do
    if [[ "$action" == install ]]; then
      printf '\n'
    fi
    run_profile "$profile" "$action" "$non_interactive"
  done
}

install() {
  local non_interactive="$1"

  check_installation_environment
  print_header
  print_section 'Profiles'
  printf '\n'

  if (( ${#INSTALLER_SELECTED_PROFILES[@]} == 0 )); then
    select_profiles "$non_interactive"
  fi

  confirm_installation
  local selected_profiles=("${INSTALLER_SELECTED_PROFILES[@]}")

  print_section 'Installation'
  run_selected_profiles install "$non_interactive" "${selected_profiles[@]}"
  printf '\n'
  print_message success 'Installation complete.'

  print_section 'Configuration'
  run_selected_profiles configure "$non_interactive" "${selected_profiles[@]}"
  printf '\n'
  print_message success 'Configuration complete.'

  run_selected_profiles finish "$non_interactive" "${selected_profiles[@]}"
}

main() {
  discover_profiles
  parse_arguments "$@"
  validate_options

  if "$INSTALLER_UPDATE"; then
    bash "$REPO_DIR/scripts/update.sh" "$REPO_DIR" || exit_with_error "$?" 'release update failed'
  else
    install "$INSTALLER_NON_INTERACTIVE"
  fi
}

main "$@"
