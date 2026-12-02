#!/usr/bin/env bash
# Instala Antidote y genera los archivos de carga de Zsh en el directorio de datos del usuario.
# Requiere Ubuntu 26.04 amd64, Git, Zsh, flock y acceso HTTPS a las fuentes oficiales.
# Interfaz interna: antidote.sh install.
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
  local checkout="$1"
  local download="$ANTIDOTE_TEMP_DIR/antidote"

  if [[ -e "$checkout" || -L "$checkout" ]]; then
    verify_checkout "$checkout"
    return
  fi

  print_message info "Downloading Antidote $ANTIDOTE_RELEASE…" 3
  run_command env GIT_TERMINAL_PROMPT=0 git clone --quiet --depth 1 --branch "$ANTIDOTE_RELEASE" \
    "$ANTIDOTE_URL" "$download"
  verify_checkout "$download"
  mv -T -- "$download" "$checkout"
}

generate_loader() {
  local data_dir="$1"
  local antidote_script="$2/antidote.zsh"
  local list_name="$3"
  local plugin_list="$REPO_DIR/config/zsh/$list_name.txt"
  local loader="$data_dir/$list_name.zsh"
  local candidate="$ANTIDOTE_TEMP_DIR/$list_name.zsh"

  # Antidote lee la lista por la entrada estándar y escribe el código de carga por la salida estándar.
  ANTIDOTE_HOME="$data_dir/bundles" GIT_TERMINAL_PROMPT=0 \
    zsh -dfc 'source "$1" && antidote bundle' antidote "$antidote_script" \
    <"$plugin_list" >"$candidate"

  if [[ ! -s "$candidate" ]]; then
    exit_with_error 1 "Antidote generated an empty loader for $list_name.txt"
  fi
  zsh -n "$candidate"
  if ! cmp -s -- "$candidate" "$loader"; then
    mv -T -- "$candidate" "$loader"
  fi
}

main() {
  local data_dir="${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/antidote"
  local checkout="$data_dir/$ANTIDOTE_RELEASE"
  local lock_fd

  if (( $# != 1 )) || [[ "$1" != install ]]; then
    exit_with_error 2 'usage: antidote.sh install'
  fi

  require_supported_platform
  require_commands git zsh flock
  if [[ "$data_dir" != /* ]]; then
    exit_with_error 4 'XDG_DATA_HOME must be absolute'
  fi
  if (( EUID == 0 )) && [[ -n "${SUDO_USER:-}" ]]; then
    exit_with_error 4 'run the installer as the owner of the environment, without sudo'
  fi

  mkdir -p -- "$data_dir"
  # El bloqueo del directorio serializa las instalaciones hasta que sale el script.
  exec {lock_fd}<"$data_dir"
  flock -x "$lock_fd"
  ANTIDOTE_TEMP_DIR="$(mktemp -d -- "$data_dir/.install.XXXXXXXX")"

  install_antidote "$checkout"
  generate_loader "$data_dir" "$checkout" plugins-pre-compinit
  generate_loader "$data_dir" "$checkout" plugins-post-compinit
  print_message success 'Antidote and Zsh plugins ready' 3
}

trap 'report_error "$LINENO"' ERR
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

main "$@"
