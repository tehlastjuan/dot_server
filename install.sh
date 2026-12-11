#!/usr/bin/env bash

set -u

declare -i _DEBUG=0

if [ -z "${HOME-}" ]; then
  _HOME_DIR="$(getent passwd \
    "$(id "${USER:-${SUDO_USER:-'nobody'}}" -u)" | cut -d ':' -f 6)"

  if [ ! -d "$_HOME_DIR" ]; then
    printf "Unable to get user's home directory. Aborting.\n"
    exit 1
  fi
else
  _HOME_DIR="$HOME"
fi

declare -r _HOME_DIR
declare -r _CONFIG_DIR="${_HOME_DIR}/.config"
declare -r _CONFIG_DIR_BACKUP="${_CONFIG_DIR}.old"

_SCRIPT_DIR=$(readlink -fs "$0")
declare -r _SCRIPT_DIR=${_SCRIPT_DIR%/*}

declare -a _FILES=(
  'bash/bashrc'
  'bash/bash_logout'
  'bash/profile'
  'vim/vimrc'
)

function _link_files() {
  local _file
  for _file in "${_FILES[@]}"; do
    local _dst_filepath _dst_backup_filepath _src_filepath
    case $_DEBUG in
      0)
        _dst_filepath="${_HOME_DIR}/.${_file##*/}"
        _dst_backup_filepath="${_CONFIG_DIR_BACKUP}/.${_file##*/}"
        _src_filepath="${_CONFIG_DIR}/${_file}"
        ;;
      1)
        _dst_filepath="${_HOME_DIR}/.${_file##*/}"
        _dst_backup_filepath="${_CONFIG_DIR_BACKUP}/.${_file##*/}"
        _src_filepath="${_SCRIPT_DIR}/${_file}"
        ;;
    esac

    if [ -L "$_dst_filepath" ]; then
      case $_DEBUG in
        0) rm -f -- "$_dst_filepath" ;;
        1) : "rm -f -- ${_dst_filepath}" ;;
      esac

    elif [ -f "$_dst_filepath" ]; then
      case $_DEBUG in
        0)
          [ -d "$_CONFIG_DIR_BACKUP" ] || mkdir -p "$_CONFIG_DIR_BACKUP"
          mv "$_dst_filepath" "${_dst_backup_filepath}"
          ;;
        1)
          : "[ -d ${_CONFIG_DIR_BACKUP} ] || mkdir -p ${_CONFIG_DIR_BACKUP}"
          : "mv ${_dst_filepath} ${_dst_backup_filepath}"
          ;;
      esac

    fi

    if [ -f "$_src_filepath" ] && [ ! -f "$_dst_filepath" ]; then
      case $_DEBUG in
        0) ln -s "$_src_filepath" "$_dst_filepath" ;;
        1) : "ln -s ${_src_filepath} ${_dst_filepath}" ;;
      esac
    fi
  done

  if [ -f "${_HOME_DIR}/.viminfo" ]; then
    case $_DEBUG in
      0)
        [ -d "$_CONFIG_DIR_BACKUP" ] || mkdir -p "$_CONFIG_DIR_BACKUP"
        mv "${_HOME_DIR}/.viminfo" "${_CONFIG_DIR_BACKUP}/.viminfo"
        ;;
      1)
        : "[ -d ${_CONFIG_DIR_BACKUP} ] || mkdir -p ${_CONFIG_DIR_BACKUP}"
        : "mv ${_HOME_DIR}/.viminfo ${_CONFIG_DIR_BACKUP}/.viminfo"
        ;;
    esac
  fi
}

function main() {
  while [ $# -ne 0 ]; do
    case "${1-}" in
      --debug) _DEBUG=1 ;;
    esac
    shift
  done

  case $_DEBUG in
    1) set -x ;;
  esac

  if [ ! -d "$_HOME_DIR" ]; then
    printf "Destination directory doesn't exist. Aborting.\n"
    exit 1
  fi

  if [[ "$_SCRIPT_DIR" != "$_CONFIG_DIR" ]]; then
    if [ -d "$_CONFIG_DIR" ]; then
      if [ -d "$_CONFIG_DIR_BACKUP" ]; then
        case $_DEBUG in
          0) mv "$_CONFIG_DIR" "${_CONFIG_DIR_BACKUP}.old" ;;
          1) : "mv ${_CONFIG_DIR} ${_CONFIG_DIR_BACKUP}.old" ;;
        esac
      else
        case $_DEBUG in
          0) mv "$_CONFIG_DIR" "$_CONFIG_DIR_BACKUP" ;;
          1) : "mv ${_CONFIG_DIR} ${_CONFIG_DIR_BACKUP}" ;;
        esac
      fi
    fi

    case $_DEBUG in
      0) mv "$_SCRIPT_DIR" "$_CONFIG_DIR" ;;
      1) : "mv ${_SCRIPT_DIR} ${_CONFIG_DIR}" ;;
    esac
  fi

  _link_files
  set +x

  return $?
}

main "$@"; exit $?

