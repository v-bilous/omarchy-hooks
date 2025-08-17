#!/bin/bash

set -euo pipefail

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') [ZELLIJ] $*"
}

error() {
  log "ERROR: $*" >&2
  return 1
}

install_zellij() {
  if command -v zellij >/dev/null 2>&1; then
    log "Zellij already installed: $(zellij --version)"
    return 0
  fi

  log "Installing Zellij via yay..."
  yay -S --noconfirm zellij || error "Failed to install Zellij"
  log "Zellij installed successfully"
}

configure_zellij() {
  log "Using default Zellij configuration"
  log "To customize, create ~/.config/zellij/config.kdl or run 'zellij setup --dump-config'"
}

main() {
  log "Setting up Zellij terminal multiplexer..."

  install_zellij
  configure_zellij

  log "Zellij setup completed successfully!"
  log "Usage:"
  log "  - Start new session: zellij"
  log "  - Attach to session: zellij attach [session-name]"
  log "  - List sessions: zellij list-sessions"
  log "  - Generate config: zellij setup --dump-config > ~/.config/zellij/config.kdl"
}

main

