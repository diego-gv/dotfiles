#!/usr/bin/env bash
# Instala Timeshift por APT y copia su configuración inicial con respaldo.
# Interfaz interna: timeshift.sh install [MODO_NO_INTERACTIVO] | configure | verify.
# shellcheck source-path=SCRIPTDIR
set -Eeuo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
readonly REPO_DIR

# shellcheck source=../../core/ui.sh
source "$REPO_DIR/core/ui.sh"
# shellcheck source=../../core/common.sh
source "$REPO_DIR/core/common.sh"
# shellcheck source=../../core/system.sh
source "$REPO_DIR/core/system.sh"

CORE_SCRIPT_NAME='timeshift'
trap 'report_error "$LINENO"' ERR
trap stop_sudo_keepalive EXIT

configure() (
  local config='/etc/timeshift/timeshift.json' cron='/etc/cron.d/timeshift-hourly'
  local template_dir="$REPO_DIR/config/timeshift"
  local mount root_type root_device root_uuid inventory device type filesystem size uuid ro number
  local selected answer template rendered
  local -a partitions=() uuids=()

  if [[ -e "$config" || -L "$config" || -e "$cron" || -L "$cron" ]]; then
    if ! read -r -p 'Apply dotfiles settings and back up any replaced Timeshift files? [y/N] ' answer ||
       [[ "$answer" != y && "$answer" != Y ]]; then
      print_message info 'Keeping the existing Timeshift configuration.' 3
      return
    fi
  fi

  mount="$(findmnt --noheadings --output FSTYPE,MAJ:MIN,UUID --target /)"
  read -r root_type root_device root_uuid <<< "$mount"
  if [[ "$root_type" == btrfs ]]; then
    print_message warning 'BTRFS root detected; configure Timeshift manually.' 3
    return
  fi
  inventory="$(lsblk --raw --paths --noheadings --output NAME,TYPE,FSTYPE,SIZE,UUID,RO,MAJ:MIN)"
  while read -r device type filesystem size uuid ro number; do
    [[ "$type" == part && -b "$device" && "$ro" == 0 && "$number" != "$root_device" &&
       "$uuid" != "$root_uuid" && "$uuid" =~ ^[[:xdigit:]-]+$ ]] || continue
    case "$filesystem" in
      ext[234]|xfs|f2fs|jfs|reiserfs|reiser4)
        partitions+=("$device ($filesystem, $size)")
        uuids+=("$uuid")
        ;;
    esac
  done <<< "$inventory"

  if (( ${#partitions[@]} == 0 )); then
    print_message warning 'No compatible snapshot partition found; configure Timeshift manually.' 3
    return
  fi

  print_message subtitle 'Snapshot device' 2
  PS3='Select a partition or Skip: '
  select selected in "${partitions[@]}" 'Skip'; do
    [[ -n "$selected" ]] || continue
    if [[ "$selected" == Skip ]]; then
      break
    fi

    uuid="${uuids[REPLY - 1]}"
    template="$(< "$template_dir/timeshift.json")"
    rendered="$(mktemp)"
    trap 'rm -f -- "$rendered"; stop_sudo_keepalive' EXIT
    printf '%s\n' "${template//@BACKUP_DEVICE_UUID@/$uuid}" > "$rendered"

    authorize_sudo false
    # install reutiliza los archivos idénticos y numera el respaldo si los sustituye.
    run_as_root install -C -m 644 --backup=numbered -T "$rendered" "$config"
    run_as_root install -C -m 644 --backup=numbered -T "$template_dir/timeshift-hourly" "$cron"
    print_message success "Snapshot destination and cron configured on $selected" 3
    return
  done
  print_message info 'Snapshot configuration skipped.' 3
)

main() {
  case "${1:-}" in
    install)
      print_message subtitle 'Timeshift' 2
      install_apt_packages --authorize "${2:-true}" timeshift
      print_message success 'Timeshift installed' 3
      ;;
    configure)
      print_message subtitle 'Timeshift' 2
      configure
      ;;
    verify)
      require_commands timeshift
      ;;
    update|uninstall)
      exit_with_error 2 "action is not implemented: $1"
      ;;
    *)
      exit_with_error 2 'missing or unknown action'
      ;;
  esac
}

main "$@"
