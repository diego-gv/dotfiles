#!/usr/bin/env bash
# Nombres de perfiles y listas ordenadas de componentes. Solo para importar; no instala nada.
# profile_components asigna las listas de instalación y configuración del perfil solicitado.
# Llamar directamente: la sustitución de comandos perdería el array en una subshell.

# Datos públicos que consume el instalador. Los arrays de Bash no se pueden exportar.
# shellcheck disable=SC2034
readonly PROFILE_NAMES=(system terminal developer desktop agents)
PROFILE_COMPONENTS=()
PROFILE_CONFIGURATION_COMPONENTS=()

profile_components() {
  PROFILE_COMPONENTS=()
  PROFILE_CONFIGURATION_COMPONENTS=()

  case "$1" in
    terminal)
      # Solo los componentes con configuración propia participan en esa fase.
      # shellcheck disable=SC2034
      PROFILE_COMPONENTS=(vim zsh starship antidote)
      # shellcheck disable=SC2034
      PROFILE_CONFIGURATION_COMPONENTS=(zsh starship)
      ;;
  esac
}
