#!/usr/bin/env bash
# Selecciona perfiles, confirma el plan y ejecuta los componentes de esta copia de trabajo.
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
# shellcheck source=scripts/profiles.sh
source "$REPO_DIR/scripts/profiles.sh"

CORE_SCRIPT_NAME='install'
INSTALLER_SELECTED_PROFILES=()
INSTALLER_NON_INTERACTIVE=false
INSTALLER_CONFIRMED=false
INSTALLER_UPDATE=false

trap 'report_error "$LINENO"' ERR
trap stop_sudo_keepalive EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

usage() {
  cat <<'HELP'
Usage: bash install.sh [options]

  --profile NAME       Select a profile; may be repeated.
  --all                Select all available profiles, including empty ones.
  --non-interactive    Require explicit selection and --yes; never prompt.
  --yes                Accept the installation plan.
  --update             Update to the latest stable release; no installation.
  --help               Show this help.
  --version            Show the installer version.
HELP
}

add_profile() {
  local profile="$1"

  if ! contains_value "$profile" "${PROFILE_NAMES[@]}"; then
    exit_with_error 2 "unsupported profile: $profile (available: ${PROFILE_NAMES[*]})"
  fi

  if ! contains_value "$profile" "${INSTALLER_SELECTED_PROFILES[@]}"; then
    INSTALLER_SELECTED_PROFILES+=("$profile")
  fi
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
        INSTALLER_SELECTED_PROFILES=("${PROFILE_NAMES[@]}")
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

select_profiles() {
  local status=0
  local index
  local profile
  local options=()

  for profile in "${PROFILE_NAMES[@]}"; do
    profile_components "$profile"
    if (( ${#PROFILE_COMPONENTS[@]} > 0 )); then
      options+=("$profile - ${PROFILE_COMPONENTS[*]}")
    else
      options+=("$profile - no configured components")
    fi
  done

  printf 'Up/Down: move | Space: toggle | Enter: continue | Esc/q: cancel\n\n'

  select_options "${options[@]}" || status=$?
  case "$status" in
    3)
      exit_with_error 3 'selection cancelled'
      ;;
    4)
      exit_with_error 4 'the menu requires an ANSI terminal; use --profile NAME to skip it'
      ;;
  esac

  if (( ${#CORE_SELECTED_OPTIONS[@]} == 0 )); then
    exit_with_error 2 'select at least one profile'
  fi

  printf '\n'
  for index in "${CORE_SELECTED_OPTIONS[@]}"; do
    add_profile "${PROFILE_NAMES[index]}"
  done
}

confirm_installation() {
  local answer
  local profile

  print_message subtitle 'Plan:'
  for profile in "${INSTALLER_SELECTED_PROFILES[@]}"; do
    profile_components "$profile"
    if (( ${#PROFILE_COMPONENTS[@]} > 0 )); then
      print_message info "$profile: install ${PROFILE_COMPONENTS[*]}." 1
      if (( ${#PROFILE_CONFIGURATION_COMPONENTS[@]} > 0 )); then
        print_message info "Configure ${PROFILE_CONFIGURATION_COMPONENTS[*]}." 2
      fi
      if [[ "$profile" == terminal ]]; then
        print_message info 'Back up existing configurations, link Zsh/Starship and set Zsh as default shell.' 2
      fi
    else
      print_message warning "$profile: no configured components; nothing to install." 1
    fi
  done
  printf '\n'

  if "$INSTALLER_CONFIRMED"; then
    return
  fi

  if ! read -r -p 'Continue? [y/N] ' answer; then
    exit_with_error 3 'installation cancelled'
  fi

  case "$answer" in
    y|Y)
      return
      ;;
    *)
      exit_with_error 3 'installation cancelled'
      ;;
  esac
}

install_selected_profiles() {
  local profile
  local component
  local index
  local component_count

  for profile in "${INSTALLER_SELECTED_PROFILES[@]}"; do
    profile_components "$profile"
    component_count=${#PROFILE_COMPONENTS[@]}
    print_message title "${profile^}" 1
    if (( component_count == 0 )); then
      print_message warning 'No configured components; skipped.' 2
      printf '\n'
      continue
    fi

    authorize_sudo "$INSTALLER_NON_INTERACTIVE"

    for index in "${!PROFILE_COMPONENTS[@]}"; do
      component="${PROFILE_COMPONENTS[index]}"
      print_message subtitle "[$((index + 1))/$component_count] ${component^}" 2
      # Cada componente gestiona los detalles de su instalación y verificación.
      bash "$REPO_DIR/scripts/components/$component.sh" install ||
        exit_with_error "$?" "component $component failed"
    done
    printf '\n'
  done
}

configure_selected_profiles() {
  local profile component

  for profile in "${INSTALLER_SELECTED_PROFILES[@]}"; do
    profile_components "$profile"
    for component in "${PROFILE_CONFIGURATION_COMPONENTS[@]}"; do
      print_message subtitle "${component^}" 1
      bash "$REPO_DIR/scripts/components/$component.sh" configure ||
        exit_with_error "$?" "configuration of $component failed"
    done
    printf '\n'
  done
}

main() {
  parse_arguments "$@"
  validate_options

  if "$INSTALLER_UPDATE"; then
    bash "$REPO_DIR/scripts/update.sh" "$REPO_DIR" || exit_with_error "$?" 'release update failed'
    return
  fi

  require_supported_platform
  require_commands git apt-get dpkg-query
  print_header
  print_section 'Profiles'

  if (( ${#INSTALLER_SELECTED_PROFILES[@]} == 0 )); then
    select_profiles
  fi

  confirm_installation
  print_section 'Installation'
  install_selected_profiles
  print_message success 'Installation complete.'

  print_section 'Configuration'
  configure_selected_profiles
  print_message success 'Configuration complete.'

  if contains_value terminal "${INSTALLER_SELECTED_PROFILES[@]}"; then
    if ! "$INSTALLER_NON_INTERACTIVE"; then
      stop_sudo_keepalive
      print_message info 'Opening the configured Zsh environment. Use exit to return to the previous shell.'
      SHELL="$(command -v zsh)"
      export SHELL
      exec zsh -i
    fi
    print_message info 'Open a new Zsh session to use the configured environment.'
  fi
}

main "$@"
