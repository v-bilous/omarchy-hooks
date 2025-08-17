#!/bin/bash

set -euo pipefail

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') [STARSHIP] $*"
}

error() {
  log "ERROR: $*" >&2
  return 1
}

install_starship() {
  if command -v starship >/dev/null 2>&1; then
    log "Starship already installed: $(starship --version)"
    return 0
  fi

  log "Installing Starship via yay..."
  yay -S --noconfirm starship || error "Failed to install Starship"
  log "Starship installed successfully"
}

configure_starship() {
  log "Using default Starship configuration"
  log "To customize, edit ~/.config/starship.toml or run 'starship config'"
}

setup_shell_integration() {
  local bashrc="${HOME}/.bashrc"
  local starship_init='eval "$(starship init bash)"'

  if [[ -f "${bashrc}" ]]; then
    if ! grep -q "starship init" "${bashrc}"; then
      log "Adding Starship initialization to ${bashrc}"
      echo "" >>"${bashrc}"
      echo "# Starship prompt" >>"${bashrc}"
      echo "${starship_init}" >>"${bashrc}"
    else
      log "Starship already configured in ${bashrc}"
    fi
  else
    log "Creating ${bashrc} and adding Starship initialization"
    echo "# Starship prompt" >"${bashrc}"
    echo "${starship_init}" >>"${bashrc}"
  fi
}

main() {
  log "Setting up Starship prompt..."

  install_starship
  configure_starship
  setup_shell_integration

  log "Starship setup completed successfully!"
  log "Restart your shell or run: source ~/.bashrc"
}

main

