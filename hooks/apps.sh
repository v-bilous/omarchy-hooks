#!/bin/bash

set -euo pipefail

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') [APPS] $*"
}

error() {
  log "ERROR: $*" >&2
  return 1
}

# Define apps with their post-installation commands
declare -A APPS_LIST=(
  ["telegram-desktop-bin"]=""
  ["omnissa-horizon-client"]=""
  ["thunderbird"]=""
  ["jetbrains-toolbox"]=""
  ["tailscale"]="sudo systemctl enable --now tailscaled"
  ["bitwarden"]=""
)

check_app_installed() {
  local app="$1"
  if yay -Qi "${app}" >/dev/null 2>&1; then
    return 0 # Installed
  else
    return 1 # Not installed
  fi
}

install_app() {
  local app="$1"
  local post_cmd="$2"

  if check_app_installed "${app}"; then
    log "${app} is already installed"
    return 0
  fi

  log "Installing ${app}..."
  if yay -S --noconfirm "${app}"; then
    log "${app} installed successfully"

    # Run post-installation command if specified
    if [[ -n "${post_cmd}" ]]; then
      log "Running post-installation command for ${app}: ${post_cmd}"
      if eval "${post_cmd}"; then
        log "Post-installation command completed for ${app}"
      else
        log "Warning: Post-installation command failed for ${app}"
        return 1
      fi
    fi
    return 0
  else
    error "Failed to install ${app}"
    return 1
  fi
}

install_all_apps() {
  local failed_apps=()
  local installed_count=0
  local skipped_count=0

  log "Starting installation of AUR applications..."

  for app in "${!APPS_LIST[@]}"; do
    local post_cmd="${APPS_LIST[${app}]}"

    if check_app_installed "${app}"; then
      log "${app} is already installed - skipping"
      ((skipped_count++))
      continue
    fi

    if install_app "${app}" "${post_cmd}"; then
      ((installed_count++))
    else
      failed_apps+=("${app}")
    fi
  done

  # Summary
  log "Apps installation summary:"
  log "  - Installed: ${installed_count}"
  log "  - Already installed (skipped): ${skipped_count}"
  log "  - Failed: ${#failed_apps[@]}"

  if [[ ${#failed_apps[@]} -gt 0 ]]; then
    log "Failed apps: ${failed_apps[*]}"
    return 1
  fi

  return 0
}

main() {
  log "Setting up AUR applications..."

  if install_all_apps; then
    log "All AUR applications setup completed successfully!"
  else
    log "Some applications failed to install. Check the logs above."
    return 1
  fi
}

main
