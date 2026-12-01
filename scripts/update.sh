#!/usr/bin/env bash
# Actualiza un clon del proyecto a la última versión estable de GitHub, conservando el trabajo local.
# Requiere Git y curl o wget. Descarga etiquetas y modifica la copia de trabajo solo si
# es posible avanzar sin fusionar historiales. No instala componentes ni solicita sudo.
# Interfaz interna: update.sh REPO_DIR.
# shellcheck source-path=SCRIPTDIR
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
readonly SCRIPT_DIR
readonly UPDATE_LATEST_URL='https://github.com/diego-gv/dotfiles/releases/latest'

# shellcheck source=../core/ui.sh
source "$SCRIPT_DIR/../core/ui.sh"
# shellcheck source=../core/common.sh
source "$SCRIPT_DIR/../core/common.sh"

CORE_SCRIPT_NAME='update'
trap 'report_error "$LINENO"' ERR

check_checkout() {
  local repo="$1"
  local top
  local branch
  local origin
  local state
  local state_path

  require_commands git

  if ! top="$(git -C "$repo" rev-parse --show-toplevel)"; then
    exit_with_error 5 'not a Git repository'
  fi
  if [[ "$top" != "$repo" ]]; then
    exit_with_error 5 'expected the repository root'
  fi

  if ! branch="$(git -C "$repo" symbolic-ref --quiet --short HEAD)"; then
    exit_with_error 5 'detached HEAD is not supported'
  fi
  if [[ "$branch" != main ]]; then
    exit_with_error 5 'expected branch main'
  fi

  if ! origin="$(git -C "$repo" remote get-url origin)"; then
    exit_with_error 5 'origin is missing'
  fi

  case "$origin" in
    https://github.com/diego-gv/dotfiles.git|git@github.com:diego-gv/dotfiles.git)
      ;;
    *)
      exit_with_error 5 'origin is not the official repository'
      ;;
  esac

  for state in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD rebase-merge rebase-apply; do
    # Resuelve las rutas de Git para admitir árboles de trabajo donde .git es un archivo.
    state_path="$(git -C "$repo" rev-parse --path-format=absolute --git-path "$state")"
    if [[ -e "$state_path" ]]; then
      exit_with_error 5 "unfinished Git operation: $state"
    fi
  done
}

find_latest_release() {
  local url
  local headers
  local release_pattern='^https://github\.com/diego-gv/dotfiles/releases/tag/(v[0-9]+\.[0-9]+\.[0-9]+)$'

  if command -v curl >/dev/null; then
    if ! url="$(curl --proto '=https' --proto-redir '=https' \
      -fsSL -o /dev/null -w '%{url_effective}' "$UPDATE_LATEST_URL")"; then
      exit_with_error 1 'could not discover the latest release'
    fi
  elif command -v wget >/dev/null; then
    if ! headers="$(wget --https-only --server-response --spider "$UPDATE_LATEST_URL" 2>&1)"; then
      exit_with_error 1 'could not discover the latest release'
    fi

    # wget informa de las redirecciones por la salida de errores; el último Location identifica la versión.
    url="$(printf '%s\n' "$headers" | sed -n 's/^  Location: \([^ ]*\).*$/\1/p' | tail -n 1)"
  else
    exit_with_error 4 'curl or wget is required to discover releases'
  fi

  if [[ ! "$url" =~ $release_pattern ]]; then
    exit_with_error 4 'latest release must have a stable vMAJOR.MINOR.PATCH tag'
  fi

  printf '%s\n' "${BASH_REMATCH[1]}"
}

apply_release() {
  local repo="$1"
  local tag="$2"
  local target
  local previous

  # Descarga solo la etiqueta de la versión; sin forzar, se rechaza reemplazar una etiqueta local distinta.
  run_command git -C "$repo" fetch --no-tags origin "refs/tags/$tag:refs/tags/$tag"
  # Resuelve tanto las etiquetas anotadas como las ligeras hasta su commit.
  target="$(git -C "$repo" rev-parse "refs/tags/$tag^{commit}")"
  previous="$(git -C "$repo" rev-parse HEAD)"

  if [[ "$previous" == "$target" ]]; then
    print_message success "Already at release $tag."
    return
  fi

  if ! git -C "$repo" merge-base --is-ancestor "$previous" "$target"; then
    print_message warning 'Commits present locally but absent from the target release:'
    run_command git -C "$repo" log --oneline "$target..HEAD"
    exit_with_error 5 'release is not a fast-forward; local commits are preserved'
  fi

  # Deja que Git rechace cambios incompatibles, incluidos los archivos ignorados. No guarda cambios
  # aparte ni ejecuta hooks: la actualización debe conservar el trabajo local sin instalar nada.
  if ! run_command git -C "$repo" -c core.hooksPath=/dev/null merge \
    --ff-only --no-autostash --no-overwrite-ignore "$target"; then
    exit_with_error 5 'update blocked; see Git diagnostics above for the affected files'
  fi

  print_message success "Updated to $tag. Release changes:"
  run_command git -C "$repo" diff --name-status "$previous" "$target"
  print_message warning 'Review changed installation scripts before rerunning install.sh; nothing was installed automatically.'
}

main() {
  if (( $# != 1 )); then
    exit_with_error 2 'usage: update.sh REPO_DIR'
  fi

  local repo="$1"
  local tag

  print_message title 'Release update'
  check_checkout "$repo"

  print_message subtitle 'Local changes (preserved):'
  run_command git -C "$repo" status --short --untracked-files=all

  tag="$(find_latest_release)" || exit "$?"
  apply_release "$repo" "$tag"
}

main "$@"
