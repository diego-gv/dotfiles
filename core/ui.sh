#!/usr/bin/env bash
# Presentación en terminal. Solo para importar; sin manejadores de señales ni opciones de Bash.

CORE_SELECTED_OPTIONS=()

# print_message TIPO MENSAJE [SANGRÍA]; cada nivel de sangría añade dos espacios.
print_message() {
  local type="$1"
  local message="$2"
  local indent="${3:-0}"
  local style
  local prefix=''
  local output_fd=1
  local color=''
  local reset=''

  case "$type" in
    title)
      style='1;34'
      ;;
    subtitle)
      style='1'
      ;;
    info)
      style='36'
      prefix='› '
      ;;
    notice)
      style='38;5;208'
      prefix='› '
      ;;
    success)
      style='32'
      prefix='✓ '
      ;;
    warning)
      style='33'
      prefix='! '
      output_fd=2
      ;;
    error)
      style='1;31'
      prefix='✗ '
      output_fd=2
      ;;
    *)
      printf 'Unknown log type: %s\n' "$type" >&2
      return 2
      ;;
  esac

  # NO_COLOR desactiva el formato incluso vacía; se comprueba su presencia, no su valor.
  if [[ -t "$output_fd" && -z "${NO_COLOR+x}" ]]; then
    color=$'\033['"${style}m"
    reset=$'\033[0m'
  fi

  printf '%*s%s%s%s%s\n' "$((indent * 2))" '' "$color" "$prefix" "$message" "$reset" >&"$output_fd"
}

print_section() {
  printf '\n'
  print_message title "── $1 ────────────────────────────"
}

run_command() {
  local exit_code=0
  local reset=''

  if [[ -t 1 && -z "${NO_COLOR+x}" ]]; then
    printf '\033[2m'
    reset=$'\033[0m'
  fi

  if [[ "$1" == --indent ]]; then
    shift
    # Los ejecutables activan pipefail para conservar el estado si falla el comando.
    "$@" 2>&1 | sed -u 's/^/      /' || exit_code=$?
  else
    "$@" || exit_code=$?
  fi

  printf '%s' "$reset"
  return "$exit_code"
}

print_header() {
  local red=''
  local yellow=''
  local green=''
  local cyan=''
  local white=''
  local reset=''

  if [[ -t 1 && -z "${NO_COLOR+x}" ]]; then
    red=$'\033[31m'
    yellow=$'\033[33m'
    green=$'\033[32m'
    cyan=$'\033[36m'
    white=$'\033[1;37m'
    reset=$'\033[0m'
  fi

  printf '\n  +--------------------------------------+\n'
  printf '  | %so%s %so%s %so%s%32s|\n' "$red" "$reset" "$yellow" "$reset" "$green" "$reset" ''
  printf '  |                                      |\n'
  printf '  | %s>_%s %sdotfiles%s%26s|\n' "$cyan" "$reset" "$white" "$reset" ''
  printf '  |                                      |\n'
  printf '  +--------------------------------------+\n\n'
}

# Recibe etiquetas y devuelve los índices seleccionados en CORE_SELECTED_OPTIONS.
# Solo redibuja las filas de opciones, sin borrar la pantalla ni ocultar el cursor.
select_options() {
  local options=("$@")
  local selected=()
  local cursor=0
  local index
  local pointer
  local checkbox
  local key
  local size columns=80 max_label label
  local color focus_color='' selected_color='' reset=''

  CORE_SELECTED_OPTIONS=()

  if [[ ! -t 0 || ! -t 1 || -z "${TERM:-}" || "$TERM" == dumb ]]; then
    return 4
  fi
  if (( ${#options[@]} == 0 )); then
    return 2
  fi

  if [[ -z "${NO_COLOR+x}" ]]; then
    focus_color=$'\033[1;36m'
    selected_color=$'\033[95m'
    reset=$'\033[0m'
  fi

  size="$(stty size 2>/dev/null)" || size=''
  if [[ "${size#* }" =~ ^[1-9][0-9]+$ ]] && (( ${size#* } > 12 )); then
    columns="${size#* }"
  fi
  # Reservamos ocho columnas para el cursor y la casilla y una para evitar saltos de línea.
  max_label=$((columns - 9))

  for index in "${!options[@]}"; do
    selected[index]=false
  done

  while true; do
    for index in "${!options[@]}"; do
      pointer=' '
      checkbox=' '
      color=''
      if (( index == cursor )); then
        pointer='>'
        color="$focus_color"
      fi
      if [[ "${selected[index]}" == true ]]; then
        checkbox='x'
        color="$selected_color"
      fi
      label="${options[index]}"
      if (( ${#label} > max_label )); then
        label="${label:0:max_label-3}..."
      fi
      printf '\033[2K%s  %s [%s] %s%s\n' "$color" "$pointer" "$checkbox" "$label" "${color:+$reset}"
    done

    # read restaura la terminal; no necesita modo de entrada sin procesar ni un manejador de limpieza.
    if ! IFS= read -rsn1 key; then
      return 3
    fi

    # Las flechas envían ESC seguido de [A/[B (u OA/OB en modo de aplicación).
    # El tiempo límite permite cancelar con Escape sin esperar más caracteres.
    if [[ "$key" == $'\033' ]]; then
      if ! IFS= read -rsn2 -t 0.1 key; then
        return 3
      fi
    fi

    case "$key" in
      '[A'|OA)
        cursor=$(( (cursor + ${#options[@]} - 1) % ${#options[@]} ))
        ;;
      '[B'|OB)
        cursor=$(( (cursor + 1) % ${#options[@]} ))
        ;;
      ' ')
        if [[ "${selected[cursor]}" == true ]]; then
          selected[cursor]=false
        else
          selected[cursor]=true
        fi
        ;;
      '')
        # read consume el salto de línea de Intro como delimitador y deja key vacía.
        break
        ;;
      q|Q)
        return 3
        ;;
    esac

    # Retrocede sobre las filas recién impresas; el siguiente dibujo las sobrescribe.
    printf '\033[%dA\r' "${#options[@]}"
  done

  for index in "${!options[@]}"; do
    if [[ "${selected[index]}" == true ]]; then
      CORE_SELECTED_OPTIONS+=("$index")
    fi
  done
}
