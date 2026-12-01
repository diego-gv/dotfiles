#!/usr/bin/env bash
# Inline terminal selection and basic messages. Import only.

CORE_SELECTED_OPTIONS=()

print_message() {
  local type="$1"
  local message="$2"
  local indent="${3:-0}"

  case "$type" in
    warning|error)
      printf '%*s%s\n' "$((indent * 2))" '' "$message" >&2
      ;;
    *)
      printf '%*s%s\n' "$((indent * 2))" '' "$message"
      ;;
  esac
}

select_options() {
  local options=("$@")
  local selected=()
  local cursor=0
  local index
  local pointer
  local checkbox
  local key
  local sequence

  CORE_SELECTED_OPTIONS=()

  if [[ ! -t 0 || ! -t 1 || -z "${TERM:-}" || "$TERM" == dumb ]]; then
    return 4
  fi
  if (( ${#options[@]} == 0 )); then
    return 2
  fi

  for index in "${!options[@]}"; do
    selected[index]=false
  done

  while true; do
    for index in "${!options[@]}"; do
      pointer=' '
      checkbox=' '
      if (( index == cursor )); then
        pointer='>'
      fi
      if [[ "${selected[index]}" == true ]]; then
        checkbox='x'
      fi
      printf '  %s [%s] %s\n' "$pointer" "$checkbox" "${options[index]}"
    done

    # read restores terminal settings itself; no raw mode or cleanup trap needed.
    if ! IFS= read -rsn1 key; then
      return 3
    fi

    # Arrow keys send ESC followed by [A/[B (or OA/OB in application mode).
    if [[ "$key" == $'\033' ]]; then
      if ! IFS= read -rsn2 -t 0.1 sequence; then
        return 3
      fi
      key="$sequence"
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
        break
        ;;
      q|Q)
        return 3
        ;;
    esac

    # Move back over the rows just printed. The next frame overwrites them.
    printf '\033[%dA\r' "${#options[@]}"
  done

  for index in "${!options[@]}"; do
    if [[ "${selected[index]}" == true ]]; then
      CORE_SELECTED_OPTIONS+=("$index")
    fi
  done
}
