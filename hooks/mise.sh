#!/bin/bash

set -euo pipefail

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') [MISE] $*"
}

error() {
  log "ERROR: $*" >&2
  return 1
}

check_mise_installation() {
  if command -v mise >/dev/null 2>&1; then
    log "Mise already installed: $(mise --version)"
    return 0
  else
    log "Mise not found, installing..."
    return 1
  fi
}

install_mise() {
  log "Installing mise via yay..."
  yay -S --noconfirm mise || error "Failed to install mise"
  log "Mise installed successfully"
}

setup_mise_shell_integration() {
  local bashrc="${HOME}/.bashrc"
  local mise_init='eval "$(mise activate bash)"'
  
  if [[ -f "${bashrc}" ]]; then
    if ! grep -q "mise activate" "${bashrc}"; then
      log "Adding mise shell integration to ${bashrc}"
      echo "" >>"${bashrc}"
      echo "# Mise runtime manager" >>"${bashrc}"
      echo "${mise_init}" >>"${bashrc}"
    else
      log "Mise already configured in ${bashrc}"
    fi
  else
    log "Creating ${bashrc} and adding mise initialization"
    echo "# Mise runtime manager" >"${bashrc}"
    echo "${mise_init}" >>"${bashrc}"
  fi
  
  # Activate mise for current session
  eval "$(mise activate bash)" || true
}

install_nodejs() {
  log "Installing Node.js LTS via mise..."
  
  # Install latest LTS version
  mise install node@lts || error "Failed to install Node.js LTS"
  log "Node.js LTS installed successfully"
  
  # Set as global default
  mise use --global node@lts || error "Failed to set Node.js as global default"
  log "Node.js set as global default"
  
  # Verify installation
  if mise which node >/dev/null 2>&1; then
    local node_version
    node_version="$(mise exec -- node --version)"
    local npm_version
    npm_version="$(mise exec -- npm --version)"
    log "Node.js installed: ${node_version}"
    log "npm installed: v${npm_version}"
  else
    error "Node.js installation verification failed"
  fi
}

check_existing_nodejs() {
  if mise list node 2>/dev/null | grep -q "node"; then
    log "Node.js already installed via mise:"
    mise list node
    
    # Check if global version is set
    if mise current node >/dev/null 2>&1; then
      local current_version
      current_version="$(mise current node)"
      log "Current global Node.js version: ${current_version}"
      return 0
    else
      log "Node.js installed but no global version set"
      return 1
    fi
  else
    log "Node.js not installed via mise"
    return 1
  fi
}

main() {
  log "Setting up mise and Node.js..."
  
  # Install mise if not present
  if ! check_mise_installation; then
    install_mise
  fi
  
  # Setup shell integration
  setup_mise_shell_integration
  
  # Check if Node.js is already installed and configured
  if check_existing_nodejs; then
    log "Node.js already properly configured"
  else
    install_nodejs
  fi
  
  log "Mise and Node.js setup completed successfully!"
  log "Restart your shell or run: source ~/.bashrc"
  log "Then verify with: node --version && npm --version"
}

main