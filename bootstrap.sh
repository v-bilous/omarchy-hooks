#!/bin/bash

set -euo pipefail

readonly REPO_URL="https://github.com/bilous/omarchy-hooks"
readonly INSTALL_DIR="${HOME}/.omarchy-hooks"
readonly TEMP_DIR="/tmp/omarchy-hooks-$$"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') [OMARCHY-BOOTSTRAP] $*"
}

error() {
    log "ERROR: $*" >&2
    exit 1
}

cleanup() {
    if [[ -d "${TEMP_DIR}" ]]; then
        rm -rf "${TEMP_DIR}"
    fi
}

trap cleanup EXIT

check_arch_linux() {
    if [[ "$(uname -s)" != "Linux" ]]; then
        error "This script is designed for Arch Linux only"
    fi
    
    if [[ ! -f /etc/arch-release ]]; then
        error "Arch Linux not detected. This script is for Arch Linux only."
    fi
    
    if ! command -v yay >/dev/null 2>&1; then
        error "yay is required but not installed. Please install yay first."
    fi
    
    log "Arch Linux with yay detected"
}

download_and_install() {
    log "Downloading Omarchy hooks..."
    
    if command -v git >/dev/null 2>&1; then
        git clone "${REPO_URL}" "${TEMP_DIR}" || error "Failed to clone repository"
    else
        error "Git is required but not installed"
    fi
    
    if [[ -d "${INSTALL_DIR}" ]]; then
        log "Removing existing installation..."
        rm -rf "${INSTALL_DIR}"
    fi
    
    log "Installing to ${INSTALL_DIR}..."
    cp -r "${TEMP_DIR}" "${INSTALL_DIR}"
    
    cd "${INSTALL_DIR}"
    chmod +x install.sh
    
    log "Running installation..."
    ./install.sh
}

main() {
    log "Starting Omarchy hooks bootstrap installation"
    check_arch_linux
    download_and_install
    log "Bootstrap installation completed!"
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi