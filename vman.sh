#!/bin/bash
# --- Enhanced Virtual Environment Manager (vman) ---
# This file should be located at $HOME/Repo/Dev/vman/vman.sh
# It should be sourced from your ~/.bashrc file.

vman() {
  # --- Configuration ---
  local VMAN_CONFIG_FILE="$HOME/.vmanrc"
  local VENV_DIR="$HOME/Repo/Dev"
  local DEFAULT_PYTHON="python3"
  local verbose=false

  # Parse global flags
  for arg in "$@"; do
    if [[ "$arg" == "--verbose" ]]; then
      verbose=true
      shift
    fi
  done

  # Load config file if it exists
  if [ -f "$VMAN_CONFIG_FILE" ]; then
    source "$VMAN_CONFIG_FILE"
  else
    echo -e "VENV_DIR=\"$VENV_DIR\"\nDEFAULT_PYTHON=\"python3\"" > "$VMAN_CONFIG_FILE"
  fi

  # --- Helper Functions for color ---
  local C_RED="\033[0;31m"
  local C_GREEN="\033[0;32m"
  local C_YELLOW="\033[0;33m"
  local C_BLUE="\033[0;34m"
  local C_RESET="\033[0m"
  # Disable colors if terminal doesn't support them
  if [ ! -t 1 ]; then
    C_RED="" C_GREEN="" C_YELLOW="" C_BLUE="" C_RESET=""
  fi

  # --- Logging Functions ---
  _vman_info() {
    echo -e "${C_BLUE}VMAN : [INFO]${C_RESET} $1"
    if [ "$verbose" = true ] && [ -n "$2" ]; then
      echo -e "${C_BLUE}VMAN : [DEBUG]${C_RESET} $2"
    fi
    echo
  }
  _vman_success() { echo -e "${C_GREEN}VMAN : [SUCCESS]${C_RESET} $1\n"; }
  _vman_warn() { echo -e "${C_YELLOW}VMAN : [WARN]${C_RESET} $1\n"; }
  _vman_error() { echo -e "${C_RED}VMAN : [ERROR]${C_RESET} $1\n"; }
  _vman_prompt() { echo -e "${C_YELLOW}VMAN : [PROMPT]${C_RESET} $1"; }
  _vman_header() { echo -e "${C_BLUE}VMAN : $1${C_RESET}\n"; }
  _vman_highlight() { echo -e "${C_YELLOW}$1${C_RESET}"; }

  # --- Help Message ---
  _vman_help() {
    _vman_header "Enhanced Virtual Environment Manager"
    echo "--------------------------------------------"
    echo "Usage: $(_vman_highlight "vman <command> [args] [--verbose]")"
    echo "Venv directory: $(_vman_highlight "$VENV_DIR")"
    echo
    echo "Commands:"
    echo "  $(_vman_highlight "create <name> [--python=<version>]")  Create a new virtual environment"
    echo "  $(_vman_highlight "create_reqs <name> [--file=<path>]")  Create a venv from requirements file"
    echo "  $(_vman_highlight "act <name>")                          Activate a virtual environment"
    echo "  $(_vman_highlight "deact")                               Deactivate the current venv"
    echo "  $(_vman_highlight "list")                                List all virtual environments"
    echo "  $(_vman_highlight "remove <name> [--force]")             Remove a virtual environment"
    echo "  $(_vman_highlight "config show")                         Show current configuration"
    echo "  $(_vman_highlight "config set-dir <path>")               Set new venv directory"
    echo "  $(_vman_highlight "version")                             Show vman version"
    echo "  $(_vman_highlight "help")                                Show this help message"
    echo "--------------------------------------------"
    echo
  }

  # --- Main Command Logic ---
  local command="$1"
  shift

  case "$command" in
    # --- CREATE ---
    "create")
      local env_name="$1"
      local python_version=""
      for arg in "$@"; do
        case "$arg" in
          --python=*) python_version=$(echo "$arg" | cut -d'=' -f2) ;;
        esac
      done

      if [ -z "$env_name" ] || [[ "$env_name" == --* ]]; then
        _vman_error "Missing environment name."
        _vman_info "Run: $(_vman_highlight "vman create <name> [--python=<version>]")"
        return 1
      fi

      if [[ ! "$env_name" =~ ^[a-zA-Z0-9_-]+$ ]]; then
        _vman_error "Invalid environment name '$(_vman_highlight "$env_name")'. Use alphanumeric characters, underscores, or hyphens."
        return 1
      fi

      local env_path="$VENV_DIR/$env_name"
      if [ -d "$env_path" ]; then
        _vman_error "Environment '$(_vman_highlight "$env_name")' already exists."
        _vman_info "Run: $(_vman_highlight "vman remove $env_name") to delete it." "Path: $env_path"
        return 1
      fi

      _vman_info "Creating environment '$(_vman_highlight "$env_name")'..."
      local python_command="${DEFAULT_PYTHON:-python3}"
      if [ -n "$python_version" ]; then
        python_command="python$python_version"
      fi

      if ! command -v "$python_command" &> /dev/null; then
        _vman_error "Python interpreter '$(_vman_highlight "$python_command")' not found."
        return 1
      fi

      if "$python_command" -m venv "$env_path"; then
        _vman_success "Created environment '$(_vman_highlight "$env_name")' with $(_vman_highlight "$python_command")."
        _vman_info "Run: $(_vman_highlight "vman act $env_name") to activate."
      else
        _vman_error "Failed to create environment '$(_vman_highlight "$env_name")'."
        rm -rf "$env_path"
        return 1
      fi
      ;;

    # --- CREATE FROM REQS ---
    "create_reqs")
      local env_name="$1"
      local req_file="requirements.txt"
      for arg in "$@"; do
        if [[ "$arg" == --file=* ]]; then
          req_file=$(echo "$arg" | cut -d'=' -f2)
        fi
      done

      if [ -z "$env_name" ] || [[ "$env_name" == --* ]]; then
        _vman_error "Missing environment name."
        _vman_info "Run: $(_vman_highlight "vman create_reqs <name> [--file=<path>]")"
        return 1
      fi

      if [[ ! "$env_name" =~ ^[a-zA-Z0-9_-]+$ ]]; then
        _vman_error "Invalid environment name '$(_vman_highlight "$env_name")'. Use alphanumeric characters, underscores, or hyphens."
        return 1
      fi

      local env_path="$VENV_DIR/$env_name"
      if [ -d "$env_path" ]; then
        _vman_error "Environment '$(_vman_highlight "$env_name")' already exists."
        _vman_info "Run: $(_vman_highlight "vman remove $env_name") to delete it." "Path: $env_path"
        return 1
      fi

      if [ ! -f "$req_file" ]; then
        _vman_error "Requirements file '$(_vman_highlight "$req_file")' not found."
        return 1
      fi

      _vman_info "Creating environment '$(_vman_highlight "$env_name")' with requirements from '$(_vman_highlight "$req_file")'..."
      if ! python3 -m venv "$env_path"; then
        _vman_error "Failed to create environment '$(_vman_highlight "$env_name")'."
        return 1
      fi

      (
        source "$env_path/bin/activate"
        _vman_info "Installing dependencies from '$(_vman_highlight "$req_file")'..."
        if pip install -r "$req_file" >/dev/null 2>&1 & then
          pid=$!
          while kill -0 $pid 2>/dev/null; do
            printf "."
            sleep 1
          done
          echo
          wait $pid
          if [ $? -eq 0 ]; then
            _vman_success "Created and populated environment '$(_vman_highlight "$env_name")'."
            _vman_info "Run: $(_vman_highlight "vman act $env_name") to activate."
          else
            _vman_error "Failed to install dependencies for '$(_vman_highlight "$env_name")'."
          fi
        else
          _vman_error "Failed to install dependencies for '$(_vman_highlight "$env_name")'."
        fi
      )
      ;;

    # --- ACTIVATE ---
    "act")
      local env_name="$1"
      if [ -z "$env_name" ]; then
        _vman_error "Missing environment name."
        _vman_info "Run: $(_vman_highlight "vman act <name>")"
        return 1
      fi

      if [[ ! "$env_name" =~ ^[a-zA-Z0-9_-]+$ ]]; then
        _vman_error "Invalid environment name '$(_vman_highlight "$env_name")'. Use alphanumeric characters, underscores, or hyphens."
        return 1
      fi

      local activate_script="$VENV_DIR/$env_name/bin/activate"
      if [ ! -f "$activate_script" ]; then
        _vman_error "Environment '$(_vman_highlight "$env_name")' not found."
        _vman_info "Check: $(_vman_highlight "$VENV_DIR/$env_name")" "Path: $activate_script"
        return 1
      fi

      if [[ "$VIRTUAL_ENV" == "$VENV_DIR/$env_name" ]]; then
        _vman_warn "Environment '$(_vman_highlight "$env_name")' is already active."
        return 0
      fi

      if [ -n "$VIRTUAL_ENV" ]; then
        _vman_info "Deactivating current environment..."
        deactivate
      fi

      _vman_info "Activating environment '$(_vman_highlight "$env_name")'..."
      source "$activate_script"
      ;;

    # --- DEACTIVATE ---
    "deact")
      if [ -n "$VIRTUAL_ENV" ]; then
        _vman_info "Deactivating environment..."
        deactivate
      else
        _vman_warn "No virtual environment is active."
      fi
      ;;

    # --- REMOVE ---
    "remove")
      local env_name="$1"
      local force=false
      for arg in "$@"; do
        if [[ "$arg" == "--force" ]]; then
          force=true
          shift
        fi
      done

      if [ -z "$env_name" ]; then
        _vman_error "Missing environment name."
        _vman_info "Run: $(_vman_highlight "vman remove <name> [--force]")"
        return 1
      fi

      if [[ ! "$env_name" =~ ^[a-zA-Z0-9_-]+$ ]]; then
        _vman_error "Invalid environment name '$(_vman_highlight "$env_name")'. Use alphanumeric characters, underscores, or hyphens."
        return 1
      fi

      local env_path="$VENV_DIR/$env_name"
      if [ ! -d "$env_path" ]; then
        _vman_error "Environment '$(_vman_highlight "$env_name")' not found."
        return 1
      fi

      if [[ "$VIRTUAL_ENV" == "$env_path" ]]; then
        _vman_info "Deactivating environment '$(_vman_highlight "$env_name")'..."
        deactivate
      fi

      if [ "$force" = false ]; then
        _vman_prompt "Remove environment '$(_vman_highlight "$env_name")' ($(_vman_highlight "$env_path"))? (y/N): "
        read -r
        echo
        if [[ ! "$REPLY" =~ ^[yY]$ ]]; then
          _vman_warn "Removal of '$(_vman_highlight "$env_name")' cancelled."
          return 0
        fi
      fi

      if rm -rf "$env_path"; then
        _vman_success "Removed environment '$(_vman_highlight "$env_name")'."
      else
        _vman_error "Failed to remove environment '$(_vman_highlight "$env_name")'. Check permissions."
      fi
      ;;

    # --- LIST ---
    "list")
      _vman_header "Virtual environments in $(_vman_highlight "$VENV_DIR")"
      local count=0
      for env_path in "$VENV_DIR"/*/bin/activate; do
        if [ -f "$env_path" ]; then
          local base_name=$(basename "$(dirname "$(dirname "$env_path")")")
          if [[ "$VIRTUAL_ENV" == "$(dirname "$(dirname "$env_path")")" ]]; then
            echo -e "  * ${C_GREEN}$base_name${C_RESET} (active)"
          else
            echo -e "  - ${C_YELLOW}$base_name${C_RESET}"
          fi
          count=$((count + 1))
        fi
      done
      if [ $count -eq 0 ]; then
        _vman_warn "No virtual environments found."
        _vman_info "Run: $(_vman_highlight "vman create <name>") to create one."
      fi
      echo
      ;;

    # --- CONFIG ---
    "config")
      local sub_command="$1"
      local new_path="$2"
      case "$sub_command" in
        "show")
          _vman_info "Venv directory: $(_vman_highlight "$VENV_DIR")"
          _vman_info "Default Python: $(_vman_highlight "${DEFAULT_PYTHON:-python3}")"
          _vman_info "Config file: $(_vman_highlight "$VMAN_CONFIG_FILE")"
          ;;
        "set-dir")
          if [ -z "$new_path" ]; then
            _vman_error "Missing directory path."
            _vman_info "Run: $(_vman_highlight "vman config set-dir <path>")"
            return 1
          fi

          if [[ "$new_path" != /* ]]; then
            new_path="$(pwd)/$new_path"
          fi
          new_path=$(realpath -m "$new_path")

          if [ ! -d "$new_path" ]; then
            _vman_prompt "Create directory '$(_vman_highlight "$new_path")'? (y/N): "
            read -r
            if [[ "$REPLY" =~ ^[yY]$ ]]; then
              if ! mkdir -p "$new_path"; then
                _vman_error "Failed to create directory '$(_vman_highlight "$new_path")'."
                return 1
              fi
              _vman_success "Created directory '$(_vman_highlight "$new_path")'."
            else
              _vman_warn "Operation cancelled."
              return 0
            fi
          fi

          echo -e "VENV_DIR=\"$new_path\"\nDEFAULT_PYTHON=\"$DEFAULT_PYTHON\"" > "$VMAN_CONFIG_FILE"
          _vman_success "Set venv directory to '$(_vman_highlight "$new_path")'."
          _vman_warn "Existing venvs are not moved."
          _vman_info "Run: $(_vman_highlight "source ~/.bashrc") to apply changes."
          ;;
        *)
          _vman_error "Unknown config command '$(_vman_highlight "$sub_command")'."
          _vman_info "Run: $(_vman_highlight "vman config [show|set-dir <path>]")"
          return 1
          ;;
      esac
      ;;

    # --- VERSION ---
    "version")
      _vman_info "vman version 1.0.0"
      ;;

    # --- HELP / DEFAULT ---
    "help" | *)
      _vman_help
      ;;
  esac
}
