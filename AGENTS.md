# Agent Guidelines for Omarchy Hooks

## Build/Test/Run Commands
- **Install**: `./install.sh` (main installation script)
- **Run single hook**: `./hooks/<hook_name>.sh` (e.g., `./hooks/starship.sh`)
- **Test installation**: Run hooks individually to test changes
- **No formal test suite**: Manual testing by running installation scripts

## Code Style & Conventions
- **Shell scripts only** (Bash 4.0+, no zsh support)
- **Safety first**: All scripts use `set -euo pipefail`
- **Function naming**: snake_case (e.g., `check_requirements`, `install_app`)
- **Variable naming**: snake_case for locals, SCREAMING_SNAKE_CASE for readonly globals
- **Readonly globals**: Use `readonly` for constants (e.g., `readonly SCRIPT_DIR`)
- **Error handling**: Use `error()` function for consistent error messages with timestamps
- **Logging**: Use `log()` function with timestamps for all output
- **Comments**: Minimal commenting, code should be self-explanatory

## Project Structure
- `install.sh`: Main entry point that orchestrates all hooks
- `hooks/`: Individual installation scripts for specific tools
- `hooks/_common/`: Shared utility functions (source with `source "${SCRIPT_DIR}/_common/backup.sh"`)
- `configs/`: Configuration files to be copied/applied
- No package.json, Makefile, or language-specific build tools

## Security & Best Practices
- Never log or commit sensitive data
- Backup existing configurations before modification
- Use proper quoting for variables containing paths
- Check for existing installations before attempting to install
- Enable required systemd services after package installation