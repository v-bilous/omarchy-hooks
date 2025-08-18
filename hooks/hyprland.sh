#!/bin/bash

set -euo pipefail

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly HYPR_CONFIG_DIR="${HOME}/.config/hypr"
readonly BINDINGS_CONFIG="${HYPR_CONFIG_DIR}/bindings.conf"
readonly INPUT_CONFIG="${HYPR_CONFIG_DIR}/input.conf"
readonly REPO_BINDINGS="${SCRIPT_DIR}/../configs/hyprland-bindings.conf"
readonly REPO_INPUT="${SCRIPT_DIR}/../configs/hyprland-input.conf"

# Source common backup functions
source "${SCRIPT_DIR}/_common/backup.sh"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') [HYPRLAND] $*"
}

error() {
  log "ERROR: $*" >&2
  return 1
}

check_hyprland() {
  if ! command -v hyprland >/dev/null 2>&1; then
    error "Hyprland is not installed. Please install Hyprland first before running this script."
  fi
  log "Hyprland found: $(hyprland --version 2>/dev/null || echo "version unknown")"
}

check_config_files() {
  if [[ ! -f "${REPO_BINDINGS}" ]]; then
    error "Repository bindings file not found: ${REPO_BINDINGS}"
  fi

  if [[ ! -f "${REPO_INPUT}" ]]; then
    error "Repository input file not found: ${REPO_INPUT}"
  fi

  log "Found repository bindings file: ${REPO_BINDINGS}"
  log "Found repository input file: ${REPO_INPUT}"
}

setup_hypr_config() {
  log "Setting up Hyprland configuration directory..."
  mkdir -p "${HYPR_CONFIG_DIR}"
}



apply_config_file() {
  local repo_file="$1"
  local target_file="$2"
  local config_type="$3"

  # Check if config is already applied (file content matches)
  if [[ -f "${target_file}" ]] && cmp -s "${repo_file}" "${target_file}"; then
    log "Omarchy ${config_type} already applied to ${target_file}"
    return 0
  fi

  # Create backup using common function
  create_backup "${target_file}" "${config_type}"

  log "Replacing ${target_file} with Omarchy ${config_type}..."
  cp "${repo_file}" "${target_file}"

  log "${config_type} replaced successfully"
}

apply_bindings() {
  apply_config_file "${REPO_BINDINGS}" "${BINDINGS_CONFIG}" "bindings"
}

apply_input() {
  apply_config_file "${REPO_INPUT}" "${INPUT_CONFIG}" "input"
}

main() {
  log "Setting up Hyprland configuration..."

  check_hyprland
  setup_hypr_config
  check_config_files
  apply_bindings
  apply_input

  log "Hyprland setup completed successfully!"
  log "Configuration files replaced:"
  log "  - Bindings: ${BINDINGS_CONFIG}"
  log "  - Input: ${INPUT_CONFIG}"
  log "Restart Hyprland or reload configuration to apply changes"
  log "To customize, edit repository files and re-run this script:"
  log "  - Bindings: ${REPO_BINDINGS}"
  log "  - Input: ${REPO_INPUT}"
}

main

