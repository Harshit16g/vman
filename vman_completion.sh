#!/bin/bash
_vman_completion() {
  local cur prev commands envs
  # Current word being completed
  cur="${COMP_WORDS[COMP_CWORD]}"
  # Previous word
  prev="${COMP_WORDS[COMP_CWORD-1]}"
  # List of vman commands
  commands="create create_reqs act deact list remove config version help"
  # Get VENV_DIR from config or default
  VENV_DIR=$(grep '^VENV_DIR=' ~/.vmanrc 2>/dev/null | cut -d'"' -f2 || echo "$HOME/Repo/Dev")

  # Clear COMPREPLY
  COMPREPLY=()

  # Case 1: Completing after 'vman'
  if [ "$prev" = "vman" ]; then
    COMPREPLY=($(compgen -W "${commands}" -- "${cur}"))
    return 0
  fi

  # Case 2: Completing for specific commands
  case "${COMP_WORDS[1]}" in
    act|remove)
      # List environment names in VENV_DIR
      envs=$(find "$VENV_DIR" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; 2>/dev/null)
      if [ "${COMP_WORDS[1]}" = "remove" ]; then
        # Include --force for remove
        COMPREPLY=($(compgen -W "${envs} --force" -- "${cur}"))
      else
        COMPREPLY=($(compgen -W "${envs}" -- "${cur}"))
      fi
      ;;
    config)
      # Suggest config subcommands
      COMPREPLY=($(compgen -W "show set-dir" -- "${cur}"))
      ;;
    create)
      # Suggest --python= for create
      if [[ "${cur}" == --python=* ]]; then
        COMPREPLY=($(compgen -W "3.6 3.7 3.8 3.9 3.10 3.11 3.12" -- "${cur#--python=}"))
      else
        COMPREPLY=($(compgen -W "--python=" -- "${cur}"))
      fi
      ;;
    create_reqs)
      # Suggest --file= and file completion
      if [[ "${cur}" == --file=* ]]; then
        COMPREPLY=($(compgen -f -- "${cur#--file=}"))
      else
        COMPREPLY=($(compgen -W "--file=" -- "${cur}"))
      fi
      ;;
  esac
}
complete -F _vman_completion vman
