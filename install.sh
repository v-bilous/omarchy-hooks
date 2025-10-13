#!/bin/bash

set -euo pipefail

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly HOOKS_DIR="${SCRIPT_DIR}/hooks"
readonly LOG_FILE="${HOME}/.omarchy-hooks.log"
readonly VERSION="1.0.0"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') [OMARCHY] $*" | tee -a "${LOG_FILE}"
}

error() {
  log "ERROR: $*" >&2
  exit 1
}

check_os() {
  if [[ "$(uname -s)" != "Linux" ]]; then
    error "This script is designed for Arch Linux only"
  fi

  if [[ ! -f /etc/arch-release ]]; then
    error "Arch Linux not detected. This script is for Arch Linux only."
  fi

  log "Arch Linux detected"
}

check_requirements() {
  local required_commands=("curl" "bash" "yay")

  for cmd in "${required_commands[@]}"; do
    if ! command -v "${cmd}" >/dev/null 2>&1; then
      error "Required command not found: ${cmd}. Please install it first."
    fi
  done

  log "All requirements satisfied"
}

run_hook() {
  local hook_name="$1"
  local hook_script="${HOOKS_DIR}/${hook_name}.sh"

  if [[ ! -f "${hook_script}" ]]; then
    log "Warning: Hook script not found: ${hook_script}"
    return 1
  fi

  if [[ ! -x "${hook_script}" ]]; then
    log "Making hook executable: ${hook_script}"
    chmod +x "${hook_script}"
  fi

  log "Running hook: ${hook_name}"

  if "${hook_script}"; then
    log "Hook completed successfully: ${hook_name}"
    return 0
  else
    log "Hook failed: ${hook_name}"
    return 1
  fi
}

main() {
  log "Starting Omarchy hooks installation (v${VERSION})"
  log "Installation directory: ${SCRIPT_DIR}"

  check_os
  check_requirements

  local hooks=("starship" "zellij" "hyprland" "waybar" "apps" "packages" "nvim")
  local failed_hooks=()

  for hook in "${hooks[@]}"; do
    if ! run_hook "${hook}"; then
      failed_hooks+=("${hook}")
    fi
  done

  if [[ ${#failed_hooks[@]} -eq 0 ]]; then
    log "All hooks completed successfully!"
    log "Please restart your shell or run: source ~/.bashrc"
  else
    log "Some hooks failed: ${failed_hooks[*]}"
    log "Check the log file for details: ${LOG_FILE}"
    exit 1
  fi
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  main "$@"
fi
