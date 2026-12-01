#!/usr/bin/env bash
# Nombres de perfiles y listas ordenadas de componentes. Solo para importar; no instala nada.
# profile_components asigna a PROFILE_COMPONENTS los componentes del perfil solicitado.
# Llamar directamente: la sustitución de comandos perdería el array en una subshell.

# Datos públicos que consume el instalador. Los arrays de Bash no se pueden exportar.
# shellcheck disable=SC2034
readonly PROFILE_NAMES=(system terminal developer desktop agents)
PROFILE_COMPONENTS=()

profile_components() {
  PROFILE_COMPONENTS=()

  case "$1" in
    terminal)
      # Array de salida que consume el instalador.
      # shellcheck disable=SC2034
      PROFILE_COMPONENTS=(vim zsh starship)
      ;;
  esac
}
