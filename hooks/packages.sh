#!/bin/bash

set -euo pipefail

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') [PACKAGES] $*"
}

error() {
  log "ERROR: $*" >&2
  return 1
}

# Define packages with their post-installation commands
declare -A PACKAGES_LIST=(
  ["awsvpnclient"]="sudo systemctl enable --now systemd-resolved.service"
  ["aws-cli-bin"]=""
  ["openssl-1.1"]=""
  ["google-java-format"]=""
)

check_package_installed() {
  local package="$1"
  if yay -Qi "${package}" >/dev/null 2>&1; then
    return 0 # Installed
  else
    return 1 # Not installed
  fi
}

install_package() {
  local package="$1"
  local post_cmd="$2"

  if check_package_installed "${package}"; then
    log "${package} is already installed"
    return 0
  fi

  log "Installing ${package}..."
  if yay -S --noconfirm "${package}"; then
    log "${package} installed successfully"

    # Run post-installation command if specified
    if [[ -n "${post_cmd}" ]]; then
      log "Running post-installation command for ${package}: ${post_cmd}"
      if eval "${post_cmd}"; then
        log "Post-installation command completed for ${package}"
      else
        log "Warning: Post-installation command failed for ${package}"
        return 1
      fi
    fi

    return 0
  else
    error "Failed to install ${package}"
    return 1
  fi
}

install_all_packages() {
  local failed_packages=()
  local installed_count=0
  local skipped_count=0

  log "Starting installation of AUR packages..."

  for package in "${!PACKAGES_LIST[@]}"; do
    local post_cmd="${PACKAGES_LIST[${package}]}"

    if check_package_installed "${package}"; then
      log "${package} is already installed - skipping"
      ((skipped_count++))
      continue
    fi

    if install_package "${package}" "${post_cmd}"; then
      ((installed_count++))
    else
      failed_packages+=("${package}")
    fi
  done

  # Summary
  log "Packages installation summary:"
  log "  - Installed: ${installed_count}"
  log "  - Already installed (skipped): ${skipped_count}"
  log "  - Failed: ${#failed_packages[@]}"

  if [[ ${#failed_packages[@]} -gt 0 ]]; then
    log "Failed packages: ${failed_packages[*]}"
    return 1
  fi

  return 0
}

main() {
  log "Setting up AUR packages..."

  if install_all_packages; then
    log "All AUR packages setup completed successfully!"
  else
    log "Some packages failed to install. Check the logs above."
    return 1
  fi
}

main
