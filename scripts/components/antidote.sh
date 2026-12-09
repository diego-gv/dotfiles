#!/usr/bin/env bash
# Instala Antidote y genera los archivos de carga de Zsh en el directorio de datos del usuario.
# El instalador comprueba la plataforma y Git. Requiere Zsh, flock y acceso HTTPS.
# Interfaz interna: antidote.sh install.
# shellcheck source-path=SCRIPTDIR
set -Eeuo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
readonly REPO_DIR

# shellcheck source=../../core/ui.sh
source "$REPO_DIR/core/ui.sh"
# shellcheck source=../../core/common.sh
source "$REPO_DIR/core/common.sh"

CORE_SCRIPT_NAME='antidote'
readonly ANTIDOTE_RELEASE='v2.4.0'
readonly ANTIDOTE_COMMIT='db7fc72fe4def06248893584f43857c0858a7a3e'
readonly ANTIDOTE_URL='https://github.com/mattmc3/antidote.git'
ANTIDOTE_TEMP_DIR=''

cleanup() {
  if [[ -n "$ANTIDOTE_TEMP_DIR" ]]; then
    rm -rf -- "$ANTIDOTE_TEMP_DIR"
  fi
}

verify_checkout() {
  local checkout="$1"
  local revision changes

  if [[ ! -f "$checkout/antidote.zsh" ]]; then
    exit_with_error 5 'Antidote checkout is incomplete; it was preserved'
  fi
  if ! revision="$(git -C "$checkout" rev-parse --verify HEAD)" || [[ "$revision" != "$ANTIDOTE_COMMIT" ]]; then
    exit_with_error 5 'Antidote checkout does not match the pinned commit; it was preserved'
  fi
  if ! changes="$(git -C "$checkout" status --porcelain --untracked-files=all)" || [[ -n "$changes" ]]; then
    exit_with_error 5 'Antidote checkout could not be verified clean; it was preserved'
  fi
}

install_antidote() {
  local checkout="$1" download="$2"

  if [[ -e "$checkout" || -L "$checkout" ]]; then
    verify_checkout "$checkout"
    return
  fi

  run_command --indent env GIT_TERMINAL_PROMPT=0 git clone --quiet --depth 1 --branch "$ANTIDOTE_RELEASE" \
    "$ANTIDOTE_URL" "$download"
  verify_checkout "$download"
  mv -T -- "$download" "$checkout"
}

generate_loader() {
  local data_dir="$1" antidote_script="$2" list_name="$3" temp_dir="$4"
  local plugin_list="$REPO_DIR/config/antidote/$list_name.txt"
  local loader="$data_dir/$list_name.zsh"
  local candidate="$temp_dir/$list_name.zsh"

  # Antidote lee la lista por la entrada estándar y escribe el código de carga por la salida estándar.
  # Los argumentos posicionales se expanden dentro de Zsh.
  # shellcheck disable=SC2016
  run_command --indent env ANTIDOTE_HOME="$data_dir/bundles" GIT_TERMINAL_PROMPT=0 \
    zsh -dfc 'source "$1" && antidote bundle >"$2"' antidote "$antidote_script" "$candidate" \
    <"$plugin_list"

  if [[ ! -s "$candidate" ]]; then
    exit_with_error 1 "Antidote generated an empty loader for $list_name.txt"
  fi
  zsh -n "$candidate"
  if ! cmp -s -- "$candidate" "$loader"; then
    mv -T -- "$candidate" "$loader"
  fi
}

install() {
  local data_dir="${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/antidote"
  local checkout="$data_dir/$ANTIDOTE_RELEASE"
  local lock_fd

  require_commands zsh flock
  if (( EUID == 0 )) && [[ -n "${SUDO_USER:-}" ]]; then
    exit_with_error 4 'run the installer as the owner of the environment, without sudo'
  fi

  mkdir -p -- "$data_dir"
  # El bloqueo del directorio serializa las instalaciones hasta que sale el script.
  exec {lock_fd}<"$data_dir"
  flock -x "$lock_fd"
  # Crea los temporales junto al destino para publicarlos por renombrado.
  ANTIDOTE_TEMP_DIR="$(mktemp -d -- "$data_dir/.install.XXXXXXXX")"

  install_antidote "$checkout" "$ANTIDOTE_TEMP_DIR/antidote"
  generate_loader "$data_dir" "$checkout/antidote.zsh" plugins-pre-compinit "$ANTIDOTE_TEMP_DIR"
  generate_loader "$data_dir" "$checkout/antidote.zsh" plugins-post-compinit "$ANTIDOTE_TEMP_DIR"
}

main() {
  case "${1:-}" in
    install)
      print_message subtitle 'Antidote' 2
      install
      print_message success 'Antidote and Zsh plugins ready' 3
      ;;
    configure)
      ;;
    verify|update|uninstall)
      exit_with_error 2 "action is not implemented: $1"
      ;;
    *)
      exit_with_error 2 'missing or unknown action'
      ;;
  esac
}

trap 'report_error "$LINENO"' ERR
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

main "$@"
