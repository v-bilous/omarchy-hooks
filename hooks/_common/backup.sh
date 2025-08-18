#!/bin/bash

# Common backup management functions for Omarchy hooks
# Usage: source "${SCRIPT_DIR}/_common/backup.sh"

cleanup_old_backups() {
  local target_file="$1"
  local config_type="$2"

  # Find all backup files for this config
  local backup_pattern="${target_file}.backup.*"
  local backup_files=($(ls -1t ${backup_pattern} 2>/dev/null || true))

  # Keep only the most recent backup, remove the rest
  if [[ ${#backup_files[@]} -gt 1 ]]; then
    local most_recent="${backup_files[0]}"
    log "Keeping most recent ${config_type} backup: $(basename "${most_recent}")"

    # Remove older backups
    for ((i = 1; i < ${#backup_files[@]}; i++)); do
      local old_backup="${backup_files[i]}"
      log "Removing old ${config_type} backup: $(basename "${old_backup}")"
      rm -f "${old_backup}"
    done
  fi
}

create_backup() {
  local target_file="$1"
  local config_type="$2"

  if [[ ! -f "${target_file}" ]]; then
    log "No existing ${config_type} file to backup"
    return 0
  fi

  local backup_file="${target_file}.backup.$(date +%s)"
  log "Backing up existing ${config_type} configuration..."
  cp "${target_file}" "${backup_file}" || error "Failed to create backup: ${backup_file}"
  log "Backup created: $(basename "${backup_file}")"

  # Clean up old backups, keep only the most recent
  cleanup_old_backups "${target_file}" "${config_type}"
}

backup_and_modify() {
  local target_file="$1"
  local config_type="$2"
  local modification_function="$3"

  # Create backup before modification
  create_backup "${target_file}" "${config_type}"

  # Apply the modification function
  if ! ${modification_function} "${target_file}"; then
    error "Failed to modify ${config_type} file: ${target_file}"
  fi

  log "${config_type} file updated successfully: ${target_file}"
}