#!/usr/bin/env bash

set -euo pipefail

UTILS_TMP_DIR=$(mktemp -d /tmp/install_utils_XXXXXX)
trap 'rm -rf -- "${UTILS_TMP_DIR-}"' EXIT HUP INT TERM

declare -r BIN_DIR="${HOME}/.local/bin"
declare -r UTILS_TMP_DIR

declare -- _OS _ARCH __ARCH

declare -a REPOS=(
  "sharkdp/bat"
  "junegunn/fzf"
  "gokcehan/lf"
  "ajeetdsouza/zoxide"
)

function _check_deps_and_machine() {
  command -v awk  &> /dev/null ||
    { printf '%s\n' "awk is not installed";  exit 1; }
  command -v curl &> /dev/null ||
    { printf '%s\n' "curl is not installed"; exit 1; }
  command -v find &> /dev/null ||
    { printf '%s\n' "find is not installed"; exit 1; }
  command -v grep &> /dev/null ||
    { printf '%s\n' "grep is not installed"; exit 1; }
  command -v tar  &> /dev/null ||
    { printf '%s\n' "tar is not installed";  exit 1; }

  if command -v uname &> /dev/null; then
    _OS=$(uname)
    _ARCH=$(uname -m)
  else
    case "${OSTYPE-}" in
      freebsd*)
        _OS='FreeBSD'
        _ARCH=$(sysctl -a | grep 'machine' | awk '{print $2}')
        ;;
      linux-gnu*)
        _OS='Linux'
        _ARCH=$(lscpu | grep 'Architecture' | awk '{print $2}')
        ;;
      *)
        printf '%s\n' 'not a *nix-like system. exiting...'
        exit 1
        ;;
    esac
  fi

  case "${_ARCH-}" in
    'aarch64'|'arm64')
      __ARCH="arm64"
      ;;
    'x86_64'|'amd64')
      __ARCH="amd64"
      ;;
    *)
      printf '%s\n' 'unknown architecture'
      exit 1
      ;;
  esac
}

function main() {
  _check_deps_and_machine || exit 1
  printf '%s\n' "Fetching ${_OS,,} binaries for ${__ARCH} architecture..."

  local _repo; for _repo in "${REPOS[@]}"; do
    local _tmp_file
    _tmp_file=$(mktemp "${UTILS_TMP_DIR}"/"${_repo##*/}"_utils_XXXXXX)

    curl -s "https://api.github.com/repos/${_repo}/releases/latest" \
      | grep 'browser_download_url.*' | grep -o 'https://[^"]*' > "$_tmp_file"
    case $? in
      !0)
        printf '%s\n' 'unable to fetch data from api.github.com'
        continue
        ;;
    esac

    local _grep_expr
    case "${_OS}" in
      'FreeBSD'|freebsd*)
        _grep_expr="freebsd.*${_ARCH}.tar.gz"
        ;;
      'Linux'|linux-gnu*)
        _grep_expr="${_repo##*/}.*${_ARCH}-unknown-linux-gnu.tar.gz"
        _grep_expr+="|linux.*${__ARCH}.tar.gz"
        _grep_expr+="|${_repo##*/}.*-${_ARCH}-unknown-linux-musl.tar"
        ;;
      *)
        printf '%s\n' 'not a *nix-like system. exiting...'
        exit 1
        ;;
    esac

    # grep stops at first match
    local _url
    _url="$(grep -Em 1 "${_grep_expr}" "$_tmp_file")"
    [ -n "${_url}" ] ||
      { printf '%s\n' "unable to fetch link"; continue; }

    local _filename="${_url##*/}"
    local _filepath="${UTILS_TMP_DIR}/${_filename}"

    if [ ! -f "${_filepath-}" ]; then
      printf 'Downloading %s... ' "$_filename"
      curl -sL "$_url" -o "$_filepath"
    fi

    [ ! -d "${UTILS_TMP_DIR}/bin" ] && mkdir -p "${UTILS_TMP_DIR}/bin"
    if tar xf "$_filepath" --directory "${UTILS_TMP_DIR}/bin"; then
      printf 'done\n'
    else
      printf '%s\n' "error: unable to untar '${_filepath}'"
      continue
    fi
  done

  [ -d "$BIN_DIR" ] || mkdir -p "$BIN_DIR"

  if find "$UTILS_TMP_DIR" \
    -type f -executable -exec cp {} "${BIN_DIR}" \; &> /dev/null; then
    local _bin
    printf -v _bin '|%s\n' "${REPOS[@]##*/}"
    find "$BIN_DIR" -type f -executable | grep -E "${_bin:1}"
  fi
}

main
