#!/usr/bin/env bash
# Registro privado de enlaces y respaldos. Requiere core/common.sh.
# Cada componente llama initialize_resources antes de modificar recursos de usuario.

readonly CORE_RESOURCE_BACKUP_NAME='original'
CORE_STATE_DIR=''

resource_state_directory() {
  printf '%s\n' "${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/v1"
}

print_backup_notice() {
  print_message notice 'Existing configuration files are backed up before replacement.'
  print_message notice "Backup location: $(resource_state_directory)/<resource>/$CORE_RESOURCE_BACKUP_NAME"
}

initialize_resources() {
  local account_home state_permissions lock_fd

  require_commands flock stat mktemp readlink getent
  account_home="$(getent passwd "$EUID" | cut -d: -f6)"
  if [[ "$HOME" != "$account_home" ]]; then
    exit_with_error 4 'run installation as the owner of the home directory, without sudo'
  fi
  if (( EUID == 0 )) && [[ -n "${SUDO_USER:-}" ]]; then
    exit_with_error 4 'run installation as the owner of the home directory, without sudo'
  fi
  CORE_STATE_DIR="$(resource_state_directory)"
  if [[ "$CORE_STATE_DIR" != /* || -L "$CORE_STATE_DIR" ]]; then
    exit_with_error 5 'invalid resource state directory'
  fi

  umask 077
  mkdir -p -- "$CORE_STATE_DIR"
  state_permissions="$(stat -c %a -- "$CORE_STATE_DIR")"
  if [[ ! -O "$CORE_STATE_DIR" || "$state_permissions" != 700 || -L "$CORE_STATE_DIR/lock" ]]; then
    exit_with_error 5 'resource state must be private and owned by the current user'
  fi
  # El descriptor permanece abierto hasta que termina el proceso del componente.
  exec {lock_fd}>>"$CORE_STATE_DIR/lock"
  if ! flock -n "$lock_fd"; then
    exit_with_error 5 'another component is configuring user resources'
  fi
}

read_link_metadata() {
  local record_dir="$1"
  local -n values="$2"
  local metadata_file="$record_dir/metadata"
  local line key value

  if [[ ! -d "$record_dir" || -L "$record_dir" || ! -f "$metadata_file" || -L "$metadata_file" ]]; then
    exit_with_error 5 'missing metadata or unsupported resource format; record preserved for inspection'
  fi

  values=()
  # Lee valores literales: conserva espacios, barras y signos = sin ejecutar contenido.
  while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ "$line" != *=* ]]; then
      exit_with_error 5 'invalid resource metadata line'
    fi
    key="${line%%=*}"
    value="${line#*=}"
    case "$key" in
      source|destination|previous|complete)
        ;;
      *)
        exit_with_error 5 'unknown resource metadata key'
        ;;
    esac
    if [[ -v values[$key] ]]; then
      exit_with_error 5 'duplicate resource metadata key'
    fi
    values["$key"]="$value"
  done < "$metadata_file"

  if (( ${#values[@]} != 4 )) ||
     [[ "${values[source]:-}" != /* || "${values[destination]:-}" != /* ||
        ! "${values[previous]:-}" =~ ^(absent|[0-9]+:[0-9]+)$ ||
        ! "${values[complete]:-}" =~ ^(true|false)$ ]]; then
    exit_with_error 5 'incomplete or invalid resource metadata'
  fi
}

write_link_metadata() {
  local record_dir="$1" source_path="$2" destination="$3" previous="$4" complete="$5"
  local temporary_file

  # El registro anterior sigue siendo válido si se interrumpe la escritura del temporal.
  temporary_file="$(mktemp "$record_dir/.metadata.XXXXXX")"
  printf '%s\n' \
    "source=$source_path" \
    "destination=$destination" \
    "previous=$previous" \
    "complete=$complete" > "$temporary_file"
  mv -T -- "$temporary_file" "$record_dir/metadata"
}

backup_link_destination() {
  local record_dir="$1" destination="$2" previous="$3"
  local backup_path="$record_dir/$CORE_RESOURCE_BACKUP_NAME"
  local current_identity

  if [[ "$previous" == absent || -e "$backup_path" || -L "$backup_path" ]]; then
    return
  fi
  if [[ ! -e "$destination" && ! -L "$destination" ]]; then
    exit_with_error 5 'original configuration disappeared before backup'
  fi
  current_identity="$(stat -c '%d:%i' -- "$destination")"
  if [[ "$current_identity" != "$previous" ]]; then
    exit_with_error 5 'original configuration changed before backup'
  fi

  mv -T -- "$destination" "$backup_path"
  print_message info "Backup saved in $backup_path" 3
}

manage_link() {
  local key="$1" source_path="$2" destination="$3"
  local record_dir="$CORE_STATE_DIR/$key"
  local temporary_dir previous
  local -A metadata=()

  if [[ ! "$key" =~ ^[a-z][a-z0-9-]*$ || "$source_path" != /* || "$destination" != /* ||
        "$source_path$destination" == *$'\n'* || ! -f "$source_path" ]]; then
    exit_with_error 4 'invalid configuration link or missing source'
  fi
  if [[ -d "$destination" && ! -L "$destination" ]]; then
    exit_with_error 5 "configuration destination is a directory: $destination"
  fi
  if [[ ! -L "$destination" && "$destination" -ef "$source_path" ]]; then
    exit_with_error 5 'configuration destination is the versioned source itself'
  fi

  if [[ -e "$record_dir" || -L "$record_dir" ]]; then
    read_link_metadata "$record_dir" metadata
    if [[ "${metadata[source]}" != "$source_path" || "${metadata[destination]}" != "$destination" ]]; then
      exit_with_error 5 'resource belongs to a different source or destination'
    fi
    if [[ "${metadata[complete]}" == true ]]; then
      if [[ ! -L "$destination" || "$(readlink -- "$destination")" != "$source_path" ]]; then
        exit_with_error 5 "managed link was changed: $destination"
      fi
      return
    fi
  else
    # Un enlace correcto preexistente se conserva sin atribuirse su creación.
    if [[ -L "$destination" && "$(readlink -- "$destination")" == "$source_path" ]]; then
      return
    fi
    previous=absent
    if [[ -e "$destination" || -L "$destination" ]]; then
      previous="$(stat -c '%d:%i' -- "$destination")"
    fi
    temporary_dir="$(mktemp -d "$CORE_STATE_DIR/.link.XXXXXX")"
    write_link_metadata "$temporary_dir" "$source_path" "$destination" "$previous" false
    mv -T -- "$temporary_dir" "$record_dir"
    read_link_metadata "$record_dir" metadata
  fi

  backup_link_destination "$record_dir" "$destination" "${metadata[previous]}"

  mkdir -p -- "$(dirname -- "$destination")"
  if [[ -e "$destination" || -L "$destination" ]]; then
    if [[ ! -L "$destination" || "$(readlink -- "$destination")" != "$source_path" ]]; then
      exit_with_error 5 "configuration destination became occupied: $destination"
    fi
  else
    ln -sT -- "$source_path" "$destination"
  fi
  write_link_metadata "$record_dir" "$source_path" "$destination" "${metadata[previous]}" true
}
