#!/usr/bin/env bash
# Instala fuentes en el directorio de datos del usuario y actualiza Fontconfig.
# Requiere APT/dpkg, HTTPS mediante curl o wget y privilegios si faltan paquetes.
# Interfaz interna: 60-fonts.sh ACCIÓN [MODO_NO_INTERACTIVO].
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
# shellcheck source=../../core/resources.sh
source "$REPO_DIR/core/resources.sh"

CORE_SCRIPT_NAME='fonts'
readonly FONTS_DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
readonly FONTS_ASSET_DIR="$FONTS_DATA_DIR/dotfiles/fonts"
readonly FONTS_LINK_DIR="$FONTS_DATA_DIR/fonts/dotfiles"
readonly MESLO_VERSION='v3.5.1'
readonly MESLO_URL="https://github.com/ryanoasis/nerd-fonts/releases/download/$MESLO_VERSION/Meslo.tar.xz"
readonly MESLO_SHA256='6b6624632dc6873dfb7681c3f818e7c01ab601ab707690b6440933bbe57e2b11'
readonly MONASPACE_VERSION='v1.400'
readonly MONASPACE_URL="https://github.com/githubnext/monaspace/releases/download/$MONASPACE_VERSION/monaspace-variable-$MONASPACE_VERSION.zip"
readonly MONASPACE_SHA256='b69a7f2a3c455c89dcb6cc23b61bb3fb8beecba728ccdebeccd80577e58de0c8'
readonly FIRA_COMMIT='f87318c072f1d9c7d075b1f702c3e4dd4df76a15'
readonly FIRA_URL="https://raw.githubusercontent.com/kencrocken/FiraCodeiScript/$FIRA_COMMIT"
FONTS_TEMP_DIR=''

cleanup() {
  stop_sudo_keepalive
  if [[ -n "$FONTS_TEMP_DIR" ]]; then
    rm -rf -- "$FONTS_TEMP_DIR"
  fi
}

install_dependencies() {
  require_commands apt-get dpkg-query
  if ! apt_package_is_installed fontconfig || ! apt_package_is_installed libarchive-tools; then
    authorize_sudo "$1"
    install_apt_packages fontconfig libarchive-tools
  fi
  require_commands fc-cache fc-list bsdtar
}

download_verified() {
  local url="$1" destination="$2" checksum="$3"

  if command -v curl >/dev/null; then
    run_command --indent curl --proto '=https' --proto-redir '=https' -fsSL "$url" -o "$destination"
  elif command -v wget >/dev/null; then
    run_command --indent wget --https-only -qO "$destination" "$url"
  else
    exit_with_error 4 'curl or wget is required to download fonts'
  fi
  if ! printf '%s  %s\n' "$checksum" "$destination" | sha256sum --check --status; then
    exit_with_error 5 "font download checksum does not match: ${destination##*/}"
  fi
}

stage_font_archive() {
  local staging="$1" url="$2" checksum="$3" pattern="$4" strip_components="$5"
  local archive="$staging.archive"

  download_verified "$url" "$archive" "$checksum"
  # Cada archivo de publicación usa su propia estructura de directorios.
  bsdtar -xf "$archive" -C "$staging" --strip-components "$strip_components" "$pattern"
}

stage_fira_fonts() {
  local staging="$1"

  download_verified "$FIRA_URL/FiraCodeiScript-Regular.ttf" "$staging/FiraCodeiScript-Regular.ttf" \
    '75b48ce16ec3addf67fc491f5eaf0fdf52aec5b8d9d70b6e16267c68579bbd3c'
  download_verified "$FIRA_URL/FiraCodeiScript-Bold.ttf" "$staging/FiraCodeiScript-Bold.ttf" \
    '06c8271e9536e094def2153fe54fc4455c134bc263f149f15aada4d132204f52'
  download_verified "$FIRA_URL/FiraCodeiScript-Italic.ttf" "$staging/FiraCodeiScript-Italic.ttf" \
    '9dc795ec45c7f4e17cec91f93dbfa033e4b6c80f87e1b78d0abfb5c2372eb231'
}

font_checksums() (
  local font

  export LC_ALL=C
  cd -- "$1" || return 1
  for font in *.ttf; do
    [[ -f "$font" && ! -L "$font" ]] || return 1
  done
  sha256sum -- *.ttf
)

install_family() {
  local name="$1" release_dir="$2" stage="$3"
  local assets="$FONTS_ASSET_DIR/$release_dir"
  local staging="$FONTS_TEMP_DIR/$release_dir"
  local font filename resource
  shift 3

  print_message subtitle "$name" 2
  if [[ -e "$assets" || -L "$assets" ]]; then
    if [[ ! -d "$assets" || -L "$assets" || ! -f "$assets/SHA256SUMS" || -L "$assets/SHA256SUMS" ]] ||
       ! font_checksums "$assets" | cmp -s -- "$assets/SHA256SUMS" -; then
      exit_with_error 5 "$name cached files could not be verified; they were preserved"
    fi
  else
    mkdir -- "$staging"
    "$stage" "$staging" "$@"
    font_checksums "$staging" > "$staging/SHA256SUMS"
    mv -T -- "$staging" "$assets"
  fi

  for font in "$assets"/*.ttf; do
    filename="${font##*/}"
    resource="${filename%.ttf}"
    resource="${resource,,}"
    manage_link "font-${resource// /-}" "$font" "$FONTS_LINK_DIR/$filename"
  done
  print_message success "$name installed" 3
}

verify_fonts() {
  local available font

  require_commands fc-list
  available="$(fc-list --format '%{file}\n')"
  for font in 'MesloLGSNerdFontMono-Regular.ttf' 'Monaspace Krypton Var.ttf' 'FiraCodeiScript-Regular.ttf'; do
    if ! grep -Fxq -- "$FONTS_LINK_DIR/$font" <<< "$available"; then
      exit_with_error 1 "Fontconfig cannot find $font"
    fi
  done
}

configure_fonts() {
  require_commands bsdtar sha256sum fc-cache fc-list
  if [[ "$FONTS_DATA_DIR" != /* || "$FONTS_DATA_DIR" == *$'\n'* ]]; then
    exit_with_error 4 'invalid font data directory'
  fi
  initialize_resources
  mkdir -p -- "$FONTS_ASSET_DIR"
  FONTS_TEMP_DIR="$(mktemp -d -- "$FONTS_ASSET_DIR/.install.XXXXXXXX")"

  install_family 'MesloLGS Nerd Font Mono' "meslo-$MESLO_VERSION" stage_font_archive "$MESLO_URL" "$MESLO_SHA256" \
    'MesloLGSNerdFontMono-*.ttf' 0
  install_family 'Monaspace Variable' "monaspace-$MONASPACE_VERSION" stage_font_archive "$MONASPACE_URL" "$MONASPACE_SHA256" \
    'Variable Fonts/Monaspace */Monaspace * Var.ttf' 2
  install_family 'Fira Code iScript' "fira-code-iscript-$FIRA_COMMIT" stage_fira_fonts
  run_command --indent fc-cache "$FONTS_LINK_DIR"
  verify_fonts
}

main() {
  case "${1:-}" in
    info)
      printf '%s\n' 'fonts - MesloLGS Nerd Font Mono, Monaspace and Fira Code iScript'
      ;;
    install)
      print_message title 'Fonts' 1
      install_dependencies "${2:-true}"
      ;;
    configure)
      printf '\n'
      print_message title 'Fonts' 1
      configure_fonts
      ;;
    verify)
      verify_fonts
      ;;
    finish)
      ;;
    update|uninstall)
      exit_with_error 2 "action is not implemented: $1"
      ;;
    *)
      exit_with_error 2 'missing or unknown profile action'
      ;;
  esac
}

trap 'report_error "$LINENO"' ERR
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

main "$@"
