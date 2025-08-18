#!/bin/bash

set -euo pipefail

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source common backup functions
source "${SCRIPT_DIR}/_common/backup.sh"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') [WAYBAR] $*"
}

error() {
  log "ERROR: $*" >&2
  return 1
}

check_requirements() {
  if ! command -v jq >/dev/null 2>&1; then
    error "jq is required for JSON manipulation but not installed. Please install it first: yay -S jq"
  fi
}

install_waybar() {
  if command -v waybar >/dev/null 2>&1; then
    log "Waybar already installed"
    return 0
  fi

  log "Installing Waybar via yay..."
  yay -S --noconfirm waybar || error "Failed to install Waybar"
  log "Waybar installed successfully"
}

configure_waybar() {
  local config_dir="${HOME}/.config/waybar"
  local config_file="${config_dir}/config.jsonc"
  local temp_file="${config_file}.tmp"

  if [[ ! -f "${config_file}" ]]; then
    log "Waybar config file not found at ${config_file}"
    log "Please run Waybar first to generate the default configuration"
    return 0
  fi

  log "Configuring Waybar for Hyprland language support..."

  # Create backup using common function
  create_backup "${config_file}" "config"

  # Convert JSONC to JSON (remove comments) and process with jq
  # Remove C-style comments and trailing commas for jq compatibility
  sed 's|//.*$||g; s|/\*.*\*/||g' "${config_file}" |
    jq --tab '
    # Check if hyprland/language is already in modules-right
    if (.["modules-right"] | index("hyprland/language")) then
      .
    else
      # Add hyprland/language as first item in modules-right
      .["modules-right"] = ["hyprland/language"] + .["modules-right"]
    end |
    # Add or update hyprland/language configuration
    .["hyprland/language"] = {
      "format": "{}",
      "format-en": "EN", 
      "format-uk": "UA"
    }
  ' >"${temp_file}" || error "Failed to process config with jq"

  # Replace original file with updated config
  mv "${temp_file}" "${config_file}" || error "Failed to update config file"

  log "Waybar configuration updated successfully using jq"
}

configure_waybar_css() {
  local config_dir="${HOME}/.config/waybar"
  local style_file="${config_dir}/style.css"

  if [[ ! -f "${style_file}" ]]; then
    log "Waybar style file not found at ${style_file}"
    log "Please run Waybar first to generate the default style configuration"
    return 0
  fi

  log "Configuring Waybar CSS for language module..."

  # Create backup using common function
  create_backup "${style_file}" "style"

  # Check if #language rule already exists
  if grep -q '#language' "${style_file}"; then
    log "#language CSS rule already exists in style.css"
    return 0
  fi

  log "Adding #language CSS styling"

  # Add the CSS rule at the end of the file
  cat >>"${style_file}" <<'EOF'

#language {
  min-width: 12px;
  margin: 0 7.5px;
}
EOF

  log "Waybar CSS styling updated successfully"
}

main() {
  log "Setting up Waybar..."

  check_requirements
  install_waybar
  configure_waybar
  configure_waybar_css

  log "Waybar setup completed successfully!"
  log "Restart Waybar to apply changes: killall waybar && waybar &"
}

main
