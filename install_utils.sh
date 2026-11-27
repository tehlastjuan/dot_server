#!/usr/bin/env bash

set -euo pipefail

declare -r BIN_DIR="$HOME/.local/bin"

declare -a REPOS=(
  "sharkdp/bat"
  "junegunn/fzf"
  "gokcehan/lf"
  "ajeetdsouza/zoxide"
)

function _download_utils() {
  command -v curl &> /dev/null ||
    { printf '%s\n' "curl is not installed"; return 1; }

  command -v tar &> /dev/null ||
    { printf '%s\n' "tar is not installed"; return 1; }

  [ ! -d "$BIN_DIR" ] && mkdir -p "$BIN_DIR"

  local _tmp_dir
  local _arch __arch
  local _filename
  local _url

  if [[ "$OSTYPE" == "freebsd"* ]]; then
    _arch=$(sysctl -a | grep 'machine' | awk '{print $2}')
    if [ -z "${_arch-}" ]; then
      printf '%s\n' 'unknown architecture'; return 1
    else
      printf '%s\n' "Fetching freeBSD binaries for ${_arch} architecture..."
    fi

  elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    if command -v uname &> /dev/null; then
      _arch=$(uname -m)
    elif command -v lscpu &> /dev/null; then
      _arch=$(lscpu | grep 'Architecture' | awk '{print $2}')
    fi
    case "$_arch" in
      'x86_64')  __arch="amd64" ;;
      'aarch64') __arch="arm64" ;;
      *)
        printf '%s\n' 'unknown architecture'
        return 1
        ;;
    esac
    printf '%s\n' "Fetching linux binaries for ${_arch} architecture..."

  else return 1; fi

  for _repo in "${REPOS[@]}"; do
    if ! _url="$(curl -s "https://api.github.com/repos/${_repo}/releases/latest" |
      grep 'browser_download_url.*')"; then
      printf '%s\n' "unable to fetch data from api.github.com"
      return 1
    fi

    # fetch bsd binaries
    if [[ "$OSTYPE" == "freebsd"* ]]; then
      if [[ $_url == *freebsd* ]]; then
        _url="$(printf '%s\n' "$_url" |
          grep -o 'https://[^"]*' |
          grep "freebsd.*${_arch}.tar.gz")"
      fi
    fi
    # fetch linux binaries
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
      if [[ "${_url}" == *linux* ]]; then
        # second grep stops at first match
        _url="$(echo "$_url" |
          grep -o 'https://[^"]*' |
          grep -m 1 "${__arch}-unknown-linux-gnu.tar.gz\|linux.*${_arch}.tar.gz\|${_repo##*/}.*-${__arch}-unknown-linux-musl.tar")"
      fi
    fi

    [ -n "${_url}" ] || { printf '%s\n' "unable to fetch link"; return 1; }
    printf '%s\n' "$_url"

    _filename="${_url##*/}"
    printf "Downloading %s... " "$_filename"

    _tmp_dir=$(mktemp -d /tmp/tmp_utils_XXXXXX)
    trap 'rm -rf -- "${_tmp_dir-}"' EXIT HUP INT TERM

    [ ! -d "${_tmp_dir}/bin" ] && mkdir -p "${_tmp_dir}/bin"
    [ -f "${_tmp_dir}/${_filename}" ] ||
      curl -s -L "$_url" -o "${_tmp_dir}/${_filename}"

    if tar xf "${_tmp_dir}/${_filename}" --directory "${_tmp_dir}/bin"; then
      printf '%s\n' "Done."
    else
      echo "unable to untar '${_tmp_dir}/${_filename}'"; return 1
    fi
  done

  if find "$_tmp_dir" -type f -executable -exec cp {} "${BIN_DIR}" \; &> /dev/null; then
    printf '%s\n' "Binary files located in ${BIN_DIR}:"

    local _binaries
    printf -v _binaries '|%s\n' "${REPOS[@]##*/}"
    ("${BIN_DIR}/*") | grep -E "^${_binaries:1}$"
  fi
}

_download_utils
