#!/bin/bash

set -euo pipefail

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly CONFIGS_DIR="$(dirname "${SCRIPT_DIR}")/configs"
readonly TARGET_DIR="${HOME}/.config"

source "${SCRIPT_DIR}/_common/backup.sh"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') [NVIM] $*"
}

error() {
  log "ERROR: $*" >&2
  return 1
}

install_nvim_config() {
  local source_config="${CONFIGS_DIR}/nvim"
  local target_config="${TARGET_DIR}/nvim"
  
  if [[ ! -d "${source_config}" ]]; then
    error "Source nvim config not found: ${source_config}"
  fi
  
  # Create .config directory if it doesn't exist
  if [[ ! -d "${TARGET_DIR}" ]]; then
    log "Creating .config directory: ${TARGET_DIR}"
    mkdir -p "${TARGET_DIR}"
  fi
  
  # Check if symlink already exists and points to correct location
  if [[ -L "${target_config}" ]]; then
    local current_target
    current_target="$(readlink "${target_config}")"
    if [[ "${current_target}" == "${source_config}" ]]; then
      log "Nvim configuration symlink already exists and points correctly"
      log "Target: ${current_target}"
      return 0
    else
      log "Existing symlink points to wrong location: ${current_target}"
      log "Removing incorrect symlink..."
      rm "${target_config}"
    fi
  elif [[ -e "${target_config}" ]]; then
    # Backup existing nvim config if it exists (file or directory)
    local backup_dir="${target_config}.backup.$(date +%s)"
    log "Backing up existing nvim configuration..."
    cp -r "${target_config}" "${backup_dir}" || error "Failed to create backup: ${backup_dir}"
    log "Backup created: $(basename "${backup_dir}")"
    
    # Clean up old backups (keep only 3 most recent)
    local backup_pattern="${target_config}.backup.*"
    local backup_dirs=($(ls -1td ${backup_pattern} 2>/dev/null || true))
    
    if [[ ${#backup_dirs[@]} -gt 3 ]]; then
      log "Cleaning up old nvim backups (keeping 3 most recent)..."
      for ((i = 3; i < ${#backup_dirs[@]}; i++)); do
        local old_backup="${backup_dirs[i]}"
        log "Removing old backup: $(basename "${old_backup}")"
        rm -rf "${old_backup}"
      done
    fi
    
    # Remove existing config to make space for symlink
    rm -rf "${target_config}"
  else
    log "No existing nvim configuration found"
  fi
  
  # Create symlink to our configuration
  log "Creating symlink to nvim configuration..."
  ln -s "${source_config}" "${target_config}" || error "Failed to create symlink"
  log "Nvim configuration symlink created successfully"
  log "Symlink: ${target_config} -> ${source_config}"
}

install_theme_symlink() {
  local target_config="${TARGET_DIR}/nvim"
  local plugins_dir="${target_config}/lua/plugins"
  local theme_symlink="${plugins_dir}/theme.lua"
  local theme_source="${HOME}/.config/omarchy/current/theme/neovim.lua"
  
  if [[ -d "${plugins_dir}" ]]; then
    # Check if symlink already exists and points to correct location
    if [[ -L "${theme_symlink}" ]]; then
      local current_target
      current_target="$(readlink "${theme_symlink}")"
      if [[ "${current_target}" == "${theme_source}" ]]; then
        log "Theme symlink already exists and points correctly"
        log "Target: ${current_target}"
        return 0
      else
        log "Existing theme symlink points to wrong location: ${current_target}"
        log "Removing incorrect symlink..."
        rm "${theme_symlink}"
      fi
    elif [[ -e "${theme_symlink}" ]]; then
      # Remove existing theme.lua if it exists (file, not symlink)
      log "Removing existing theme.lua file..."
      rm -f "${theme_symlink}"
    fi
    
    # Create symlink to theme file
    log "Creating theme symlink..."
    ln -s "${theme_source}" "${theme_symlink}" || error "Failed to create theme symlink"
    log "Theme symlink created: ${theme_symlink} -> ${theme_source}"
  else
    log "Warning: Plugins directory not found: ${plugins_dir}"
  fi
}

check_nvim_installation() {
  if ! command -v nvim >/dev/null 2>&1; then
    log "Warning: Neovim is not installed. Consider installing it with: yay -S neovim"
    log "Configuration will still be installed for when you install Neovim"
  else
    log "Neovim found: $(nvim --version | head -n1)"
  fi
}

main() {
  log "Setting up Neovim configuration..."
  
  check_nvim_installation
  install_nvim_config
  install_theme_symlink
  
  log "Neovim configuration setup completed successfully!"
  log "Launch nvim to initialize the configuration"
}

main