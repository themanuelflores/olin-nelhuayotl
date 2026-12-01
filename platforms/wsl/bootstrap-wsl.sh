#!/usr/bin/env bash
# ==============================================================================
# Olin Nelhuayotl - WSL2 Guest Conditioning & Shell Controls Setup
# ==============================================================================
# Conditions a WSL2 Linux distribution to operate as an Olin Tlanextli compute
# node:
#   - Verifies WSL2 kernel, CUDA passthrough (nvidia-smi), and Docker permissions
#   - Idempotently installs shell controls (game-on, game-off, docker-status)
#   - Stages and registers the Windows Task Scheduler game watcher on demand
#
# Usage:
#   ./platforms/wsl/bootstrap-wsl.sh                     # Condition WSL guest & shell profiles
#   ./platforms/wsl/bootstrap-wsl.sh --install-watcher   # Stage & register Windows game watcher
#   ./platforms/wsl/bootstrap-wsl.sh --uninstall-watcher # Unregister Windows game watcher
#   ./platforms/wsl/bootstrap-wsl.sh --uninstall         # Remove shell profile integration
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
FUNCTIONS_FILE="$SCRIPT_DIR/docker_desktop_functions.sh"

BLOCK_START="# >>> olin-nelhuayotl wsl-docker-controls >>>"
BLOCK_END="# <<< olin-nelhuayotl wsl-docker-controls <<<"
LEGACY_BLOCK_START="# >>> garden-world wsl-docker-controls >>>"
LEGACY_BLOCK_END="# <<< garden-world wsl-docker-controls <<<"

echo "========================================================"
echo " Olin Nelhuayotl - Olin Tlanextli WSL2 Guest Conditioning"
echo "========================================================"

# 1. Environment & Interop Checks
if ! grep -qi microsoft /proc/version 2>/dev/null && [ -z "${WSL_DISTRO_NAME:-}" ]; then
    echo "Notice: /proc/version does not indicate a standard WSL2 kernel."
    echo "Continuing setup, but Windows interop commands only operate inside WSL2."
fi

for _win_path in \
    "/mnt/c/Windows/System32" \
    "/mnt/c/Windows" \
    "/mnt/c/Windows/System32/WindowsPowerShell/v1.0" \
    "/mnt/c/Program Files/PowerShell/7"; do
    if [ -d "$_win_path" ]; then
        case ":$PATH:" in
            *":$_win_path:"*) ;;
            *) export PATH="$PATH:$_win_path" ;;
        esac
    fi
done

_olin_powershell() {
    if command -v powershell.exe >/dev/null 2>&1; then
        powershell.exe "$@"
    elif [ -x "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe" ]; then
        /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe "$@"
    elif command -v pwsh.exe >/dev/null 2>&1; then
        pwsh.exe "$@"
    elif [ -x "/mnt/c/Program Files/PowerShell/7/pwsh.exe" ]; then
        "/mnt/c/Program Files/PowerShell/7/pwsh.exe" "$@"
    else
        echo "Error: powershell.exe not accessible. Is /mnt/c mounted?" >&2
        return 1
    fi
}

chmod +x "$FUNCTIONS_FILE"

# 2. Watcher Install / Uninstall Subcommands
if [ "${1:-}" = "--install-watcher" ]; then
    echo "Staging and registering Automated Game Mode Watcher in Windows..."
    win_profile_path=$(_olin_powershell -NoProfile -Command "[Environment]::GetFolderPath('UserProfile')" 2>/dev/null | tr -d '\r')
    if [ -z "$win_profile_path" ]; then
        echo "Error: Could not determine Windows UserProfile via powershell.exe." >&2
        exit 1
    fi

    wsl_profile_path=$(wslpath -u "$win_profile_path" 2>/dev/null)
    if [ -z "$wsl_profile_path" ]; then
        echo "Error: Could not resolve WSL path for: $win_profile_path" >&2
        exit 1
    fi

    dest_dir="$wsl_profile_path/.olin"
    mkdir -p "$dest_dir"
    cp "$SCRIPT_DIR/auto_game_mode_watcher.ps1" "$dest_dir/auto_game_mode_watcher.ps1"
    cp "$SCRIPT_DIR/register_game_watcher_task.ps1" "$dest_dir/register_game_watcher_task.ps1"

    echo "Staged watcher scripts to local Windows disk: $win_profile_path\\.olin"
    _olin_powershell -NoProfile -ExecutionPolicy Bypass -File "$win_profile_path\\.olin\\register_game_watcher_task.ps1"
    exit 0
fi

if [ "${1:-}" = "--uninstall-watcher" ]; then
    echo "Unregistering Automated Game Mode Watcher..."
    win_profile_path=$(_olin_powershell -NoProfile -Command "[Environment]::GetFolderPath('UserProfile')" 2>/dev/null | tr -d '\r')
    if [ -n "$win_profile_path" ]; then
        _olin_powershell -NoProfile -ExecutionPolicy Bypass -File "$win_profile_path\\.olin\\register_game_watcher_task.ps1" -Uninstall
    fi
    exit 0
fi

# 3. Resolve Target Shell Profiles
TARGET_PROFILES=()
[ -f "$HOME/.bashrc" ] && TARGET_PROFILES+=("$HOME/.bashrc")
[ -f "$HOME/.zshrc" ] && TARGET_PROFILES+=("$HOME/.zshrc")

if [ ${#TARGET_PROFILES[@]} -eq 0 ]; then
    TARGET_PROFILES=("$HOME/.bashrc")
    touch "$HOME/.bashrc"
fi

strip_block() {
    local file="$1"
    local start_marker="$2"
    local end_marker="$3"
    if grep -qF "$start_marker" "$file" 2>/dev/null; then
        local tmp
        tmp="$(mktemp)"
        awk -v s="$start_marker" -v e="$end_marker" '
            index($0, s) { skip=1; next }
            index($0, e) { skip=0; next }
            !skip { print }
        ' "$file" > "$tmp"
        mv "$tmp" "$file"
        return 0
    fi
    return 1
}

if [ "${1:-}" = "--uninstall" ]; then
    echo "Removing Olin Nelhuayotl controls from shell profiles..."
    for profile in "${TARGET_PROFILES[@]}"; do
        strip_block "$profile" "$BLOCK_START" "$BLOCK_END" && echo "  Removed modern block from: $profile" || true
        strip_block "$profile" "$LEGACY_BLOCK_START" "$LEGACY_BLOCK_END" && echo "  Removed legacy block from: $profile" || true
    done
    echo "Uninstallation complete."
    exit 0
fi

# 4. CUDA & Docker Sanity Checks
echo "Checking CUDA passthrough inside WSL2..."
if command -v nvidia-smi >/dev/null 2>&1; then
    nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader || true
else
    echo "Warning: nvidia-smi not found in WSL2 PATH. Verify NVIDIA Windows driver & WSL2 GPU support."
fi

if getent group docker >/dev/null 2>&1; then
    if ! id -nG "$USER" | grep -qw docker; then
        echo "Notice: User '$USER' is not in the 'docker' group. Run: sudo usermod -aG docker $USER"
    fi
fi

# 5. Idempotently Register Shell Controls
SNIPPET=$(cat <<EOF
$BLOCK_START
# Added by Olin Nelhuayotl WSL2 conditioning on $(date '+%Y-%m-%d %H:%M:%S')
export OLIN_ROOT="$REPO_ROOT"
[ -f "$FUNCTIONS_FILE" ] && source "$FUNCTIONS_FILE"
$BLOCK_END
EOF
)

for profile in "${TARGET_PROFILES[@]}"; do
    echo "Configuring profile: $profile..."
    strip_block "$profile" "$BLOCK_START" "$BLOCK_END" || true
    strip_block "$profile" "$LEGACY_BLOCK_START" "$LEGACY_BLOCK_END" || true
    printf "\n%s\n" "$SNIPPET" >> "$profile"
    echo "  Registered Olin Nelhuayotl WSL controls in $profile."
done

echo ""
echo "========================================================"
echo " WSL2 Guest Conditioning Complete"
echo "========================================================"
echo "Reload your shell session:"
echo "  source ${TARGET_PROFILES[0]}"
echo ""
echo "Available commands:"
echo "  restart-docker | game-on | game-off | docker-status | game-watcher"
echo "========================================================"
