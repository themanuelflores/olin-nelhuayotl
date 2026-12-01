#!/usr/bin/env bash
# ==============================================================================
# Olin Nelhuayotl - Olin Tlanextli (Windows 11 / WSL2 Compute Node)
# WSL Docker Desktop, Kubernetes Cordon/Drain & Gaming Mode Controls
# ==============================================================================
# Provides:
#   - restart-docker : Cleanly restarts Docker Desktop from WSL CLI.
#   - game-on        : Stops compute workloads (releasing 100% GPU VRAM) and
#                      terminates Docker Desktop so Windows games run natively.
#   - game-off       : Starts Docker Desktop, waits for daemon readiness, and
#                      restores compute workloads (tasks resume from Redis).
#   - docker-status  : Displays current daemon and compute stack status.
#   - game-watcher   : Manages the Windows Task Scheduler background watcher.
#
# Environment Variables:
#   OLIN_ROOT               : Path to olin-nelhuayotl repository root
#   OLIN_ORCHESTRATOR       : "compose" (default) or "k3s"
#   OLIN_TLANEXTLI_COMPOSE  : Path to compute Docker Compose file
#   OLIN_K8S_NODE_NAME      : Kubernetes node name (default: olin-tlanextli)
#   OLIN_COMPOSE_PROJECTS   : Space-separated Compose project labels to manage
# ==============================================================================

_OLIN_WSL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"
export OLIN_ROOT="${OLIN_ROOT:-$(cd "$_OLIN_WSL_DIR/../.." 2>/dev/null && pwd)}"
export OLIN_ORCHESTRATOR="${OLIN_ORCHESTRATOR:-compose}"
export OLIN_K8S_NODE_NAME="${OLIN_K8S_NODE_NAME:-olin-tlanextli}"
export OLIN_COMPOSE_PROJECTS="${OLIN_COMPOSE_PROJECTS:-olin-tlanextli stacks windows-compute}"
export OLIN_TLANEXTLI_COMPOSE="${OLIN_TLANEXTLI_COMPOSE:-}"

# Idempotent Windows host binary PATH guards (essential for SSH sessions into WSL)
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

_olin_start_docker_desktop() {
    if _olin_powershell -NoProfile -Command "Start-Process 'C:\Program Files\Docker\Docker\Docker Desktop.exe'" >/dev/null 2>&1; then
        return 0
    elif command -v cmd.exe >/dev/null 2>&1; then
        cmd.exe /c 'start "" "C:\Program Files\Docker\Docker\Docker Desktop.exe"' >/dev/null 2>&1
    elif [ -x "/mnt/c/Windows/System32/cmd.exe" ]; then
        /mnt/c/Windows/System32/cmd.exe /c 'start "" "C:\Program Files\Docker\Docker\Docker Desktop.exe"' >/dev/null 2>&1
    else
        echo "Error: Neither powershell.exe nor cmd.exe accessible via WSL interop." >&2
        return 1
    fi
}

_olin_kill_docker_desktop() {
    if command -v taskkill.exe >/dev/null 2>&1; then
        taskkill.exe /F /IM "Docker Desktop.exe" /IM "com.docker.backend.exe" /IM "com.docker.proxy.exe" >/dev/null 2>&1 || true
    elif [ -x "/mnt/c/Windows/System32/taskkill.exe" ]; then
        /mnt/c/Windows/System32/taskkill.exe /F /IM "Docker Desktop.exe" /IM "com.docker.backend.exe" /IM "com.docker.proxy.exe" >/dev/null 2>&1 || true
    elif _olin_powershell -NoProfile -Command "Stop-Process -Name 'Docker Desktop', 'com.docker.backend', 'com.docker.proxy' -Force -ErrorAction SilentlyContinue" >/dev/null 2>&1; then
        return 0
    elif command -v cmd.exe >/dev/null 2>&1; then
        cmd.exe /c 'taskkill /F /IM "Docker Desktop.exe" /IM "com.docker.backend.exe" /IM "com.docker.proxy.exe"' >/dev/null 2>&1 || true
    fi
}

_olin_docker_compose() {
    local compose_file="$OLIN_TLANEXTLI_COMPOSE"
    if [ -z "$compose_file" ] || [ ! -f "$compose_file" ]; then
        echo "Notice: OLIN_TLANEXTLI_COMPOSE is unset or not found; skipping compose command." >&2
        return 1
    fi

    local compose_dir
    compose_dir="$(dirname "$compose_file")"
    local env_file="${OLIN_ENV_FILE:-$compose_dir/../.env}"
    [ ! -f "$env_file" ] && env_file="$compose_dir/../op.env"

    if command -v op >/dev/null 2>&1 && [ -f "$env_file" ]; then
        op run --no-masking --env-file="$env_file" -- docker compose -f "$compose_file" "$@"
    else
        if [ -f "$env_file" ] && grep -q "op://" "$env_file" 2>/dev/null; then
            echo "Warning: 1Password references detected in $env_file, but 'op' CLI is unavailable." >&2
        fi
        docker compose -f "$compose_file" "$@"
    fi
}

_olin_get_stack_container_ids() {
    local ids=""
    local project
    for project in $OLIN_COMPOSE_PROJECTS; do
        ids=$(docker ps -q --filter "label=com.docker.compose.project=$project" 2>/dev/null)
        [ -n "$ids" ] && break
    done

    if [ -z "$ids" ]; then
        ids=$(docker ps -q \
            --filter "name=worker_" \
            --filter "name=ollama" \
            --filter "name=alloy" \
            --filter "name=gpu_" \
            --filter "name=wrapper-gateway" 2>/dev/null)
    fi
    echo "$ids"
}

_olin_show_containers() {
    local running=""
    local project
    for project in $OLIN_COMPOSE_PROJECTS; do
        running=$(docker ps --filter "label=com.docker.compose.project=$project" \
            --format "table {{.Names}}\t{{.Status}}\t{{.Image}}" 2>/dev/null)
        if [ -n "$running" ] && [ "$(echo "$running" | wc -l)" -gt 1 ]; then
            echo "$running"
            return 0
        fi
    done

    local fallback
    fallback=$(docker ps \
        --filter "name=worker_" \
        --filter "name=ollama" \
        --filter "name=alloy" \
        --filter "name=gpu_" \
        --filter "name=wrapper-gateway" \
        --format "table {{.Names}}\t{{.Status}}\t{{.Image}}" 2>/dev/null)

    if [ -n "$fallback" ] && [ "$(echo "$fallback" | wc -l)" -gt 1 ]; then
        echo "$fallback"
    else
        echo "No compute stack containers currently running."
    fi
}

restart-docker() {
    echo "[Olin Tlanextli] Stopping Docker Desktop processes..."
    _olin_kill_docker_desktop

    echo "[Olin Tlanextli] Starting Docker Desktop on Windows host..."
    _olin_start_docker_desktop || return 1

    echo "[Olin Tlanextli] Waiting for Docker daemon to become responsive..."
    local elapsed=0
    local timeout=90
    until docker info >/dev/null 2>&1; do
        sleep 2
        elapsed=$((elapsed + 2))
        if [ "$elapsed" -ge "$timeout" ]; then
            echo ""
            echo "Error: Timed out after ${timeout}s waiting for Docker daemon." >&2
            return 1
        fi
        printf "."
    done
    echo ""
    echo "[Olin Tlanextli] Docker Desktop is online and responsive."
}

game-on() {
    echo "[Game Mode] Preparing Olin Tlanextli for gaming..."

    if [ "$OLIN_ORCHESTRATOR" = "k3s" ] || [ "$OLIN_ORCHESTRATOR" = "kubernetes" ]; then
        if command -v kubectl >/dev/null 2>&1; then
            echo "[Game Mode] Cordoning and draining Kubernetes node: $OLIN_K8S_NODE_NAME"
            kubectl cordon "$OLIN_K8S_NODE_NAME" >/dev/null 2>&1 || true
            kubectl drain "$OLIN_K8S_NODE_NAME" \
                --ignore-daemonsets \
                --delete-emptydir-data \
                --force \
                --timeout=45s >/dev/null 2>&1 || true
        fi
    fi

    if docker info >/dev/null 2>&1; then
        echo "[Game Mode] Gracefully stopping compute containers to destroy CUDA contexts..."
        local cids
        cids=$(_olin_get_stack_container_ids)
        if [ -n "$cids" ]; then
            # shellcheck disable=SC2086
            docker stop $cids >/dev/null 2>&1 || true
        fi
        if [ -n "$OLIN_TLANEXTLI_COMPOSE" ] && [ -f "$OLIN_TLANEXTLI_COMPOSE" ]; then
            _olin_docker_compose stop >/dev/null 2>&1 || true
        fi
    else
        echo "[Game Mode] Docker daemon not reachable; skipping container stop."
    fi

    echo "[Game Mode] Terminating Docker Desktop to reclaim WSL2 RAM and CPU..."
    _olin_kill_docker_desktop

    echo "[Game Mode] 100% of GPU VRAM and host RAM released for gaming."
}

game-off() {
    echo "[Compute Mode] Restoring Olin Tlanextli compute environment..."

    restart-docker || {
        echo "Error: Failed to restart Docker Desktop." >&2
        return 1
    }

    if [ "$OLIN_ORCHESTRATOR" = "k3s" ] || [ "$OLIN_ORCHESTRATOR" = "kubernetes" ]; then
        if command -v kubectl >/dev/null 2>&1; then
            echo "[Compute Mode] Uncordoning Kubernetes node: $OLIN_K8S_NODE_NAME"
            kubectl uncordon "$OLIN_K8S_NODE_NAME" >/dev/null 2>&1 || true
        fi
    elif [ -n "$OLIN_TLANEXTLI_COMPOSE" ] && [ -f "$OLIN_TLANEXTLI_COMPOSE" ]; then
        echo "[Compute Mode] Bringing compute Compose stack online..."
        _olin_docker_compose up -d
    fi

    echo "[Compute Mode] Olin Tlanextli online. Workers will resume pending tasks from Redis (Olin Yacantli)."
}

docker-status() {
    echo "=== Docker Daemon Status ==="
    if docker info >/dev/null 2>&1; then
        echo "Status: Running (Orchestrator: $OLIN_ORCHESTRATOR)"
        echo ""
        echo "=== Olin Tlanextli Compute Stack Containers ==="
        _olin_show_containers
    else
        echo "Status: Stopped or Unreachable"
    fi
}

game-watcher() {
    local action="${1:-status}"
    case "$action" in
        status|Status)
            local win_profile_path
            win_profile_path=$(_olin_powershell -NoProfile -Command "[Environment]::GetFolderPath('UserProfile')" 2>/dev/null | tr -d '\r')
            if [ -n "$win_profile_path" ]; then
                local wsl_profile_path
                wsl_profile_path=$(wslpath -u "$win_profile_path" 2>/dev/null)
                if [ -n "$wsl_profile_path" ] && [ -d "$wsl_profile_path/.olin" ]; then
                    cp "$_OLIN_WSL_DIR/auto_game_mode_watcher.ps1" "$wsl_profile_path/.olin/" 2>/dev/null || true
                    cp "$_OLIN_WSL_DIR/register_game_watcher_task.ps1" "$wsl_profile_path/.olin/" 2>/dev/null || true
                fi
            fi

            _olin_powershell -NoProfile -ExecutionPolicy Bypass -Command '& "$env:USERPROFILE\.olin\register_game_watcher_task.ps1" -Status'

            echo ""
            echo "=== Compute Stack Containers ==="
            if docker info >/dev/null 2>&1; then
                _olin_show_containers
            else
                echo "Docker Daemon: Stopped (Zero GPU compute / VRAM released)"
            fi
            ;;
        start|Start)
            _olin_powershell -NoProfile -ExecutionPolicy Bypass -Command 'Start-ScheduledTask -TaskName "OlinTlanextliGameWatcher"'
            echo "Started background task OlinTlanextliGameWatcher."
            ;;
        stop|Stop)
            _olin_powershell -NoProfile -ExecutionPolicy Bypass -Command 'Stop-ScheduledTask -TaskName "OlinTlanextliGameWatcher"'
            echo "Stopped background task OlinTlanextliGameWatcher."
            ;;
        restart|Restart)
            _olin_powershell -NoProfile -ExecutionPolicy Bypass -Command 'Stop-ScheduledTask -TaskName "OlinTlanextliGameWatcher" -ErrorAction SilentlyContinue; Start-ScheduledTask -TaskName "OlinTlanextliGameWatcher"'
            echo "Restarted background task OlinTlanextliGameWatcher."
            ;;
        install|Install)
            "$_OLIN_WSL_DIR/bootstrap-wsl.sh" --install-watcher
            ;;
        uninstall|Uninstall)
            "$_OLIN_WSL_DIR/bootstrap-wsl.sh" --uninstall-watcher
            ;;
        *)
            echo "Usage: game-watcher [status|start|stop|restart|install|uninstall]"
            return 1
            ;;
    esac
}

if [ "${BASH_SOURCE[0]}" = "$0" ] && [ "${1:-}" != "" ]; then
    case "$1" in
        restart-docker|game-on|game-off|docker-status|game-watcher)
            "$1" "${@:2}"
            ;;
        *)
            echo "Unknown command: $1"
            echo "Usage: $0 [restart-docker|game-on|game-off|docker-status|game-watcher]"
            exit 1
            ;;
    esac
fi
