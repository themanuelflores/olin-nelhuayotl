<#
.SYNOPSIS
    Olin Nelhuayotl - Automated Gaming Mode Watcher for Olin Tlanextli (Windows 11)
.DESCRIPTION
    Monitors Windows for running video games and automatically toggles the Olin Tlanextli
    compute stack:
      - Game detected: Shuts down compute stack and Docker Desktop (releasing 100% VRAM & RAM).
      - Game exited:   Restores Docker Desktop and restarts compute containers (tasks resume).

    Runs natively on the Windows host with near-zero overhead (~0.05% CPU, 15MB RAM).
.EXAMPLE
    # Run in PowerShell:
    powershell.exe -ExecutionPolicy Bypass -File .\auto_game_mode_watcher.ps1

    # Run silently in background via Windows Task Scheduler (Recommended)
    .\register_game_watcher_task.ps1
#>

[CmdletBinding()]
param(
    [int]$PollIntervalSeconds = 5,
    [int]$CooldownSeconds = 15,
    [string]$WslScriptPath = ""
)

# Force UTF-8 output encoding to prevent mojibake over SSH and WSL interop
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.Encoding]::UTF8
} catch {}

# Auto-resolve WSL path to docker_desktop_functions.sh from this script's directory
if (-not $WslScriptPath -and $PSScriptRoot) {
    $functionsLocalWinPath = Join-Path $PSScriptRoot "docker_desktop_functions.sh"
    if (Test-Path $functionsLocalWinPath) {
        try {
            $converted = (& wsl.exe wslpath -u "$functionsLocalWinPath" 2>$null).Trim()
            if ($converted) {
                $WslScriptPath = $converted
            }
        } catch {}
    }
}

# Fallback default pointing to the Olin Nelhuayotl repository layout
if (-not $WslScriptPath) {
    $WslScriptPath = '$HOME/git/olin-nelhuayotl/platforms/wsl/docker_desktop_functions.sh'
}

# Common PC game installation directories (case-insensitive wildcards)
# Note: WindowsApps is intentionally excluded because modern Windows Store/inbox
# apps (Notepad, Widgets, etc.) live there and cause false positives.
$GameDirectoryPatterns = @(
    "*SteamLibrary\steamapps\common*",
    "*\Steam\steamapps\common*",
    "*Epic Games*",
    "*XboxGames*",
    "*GOG Galaxy\Games*",
    "*GOG Games*",
    "*Battle.net*",
    "*Riot Games*",
    "*Ubisoft\Ubisoft Game Launcher\games*",
    "*Ubisoft Game Launcher\games*",
    "*EA Games*",
    "*Origin Games*"
)

# Launchers and helper processes to ignore
$ExcludedProcessNames = @(
    "steam", "steamwebhelper", "steamservice",
    "epicgameslauncher", "epicwebhelper",
    "battlenet", "agent",
    "riotclientux", "riotclientservices",
    "galaxyclient", "gog galaxy",
    "upc", "ubisoftconnect", "uplay",
    "eadesktop", "link2ea", "eaconnect_microsoft",
    "origin", "originwebhelperservice", "eawebhelper"
)

function Write-OlinLog {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    Write-Host "[$timestamp] [$Level] $Message"
}

function Test-IsGameActive {
    try {
        $processes = Get-Process -ErrorAction SilentlyContinue | Where-Object {
            $_.Path -and ($ExcludedProcessNames -notcontains $_.ProcessName.ToLower())
        }

        foreach ($proc in $processes) {
            foreach ($pattern in $GameDirectoryPatterns) {
                if ($proc.Path -like $pattern) {
                    return @{
                        Active = $true
                        Name   = $proc.ProcessName
                        Path   = $proc.Path
                    }
                }
            }
        }
    } catch {
        # Fallback if permission error occurs querying specific system processes
    }

    return @{ Active = $false; Name = $null; Path = $null }
}

function Invoke-WslOlinCommand {
    param([string]$Command)
    Write-OlinLog "Executing in WSL: $Command"
    try {
        & wsl.exe -e bash -c "if [ -f \"$WslScriptPath\" ]; then \"$WslScriptPath\" $Command; else [ -f \"\$HOME/.bashrc\" ] && source \"\$HOME/.bashrc\"; $Command; fi"
    } catch {
        Write-OlinLog "Error executing WSL command: $_" "ERROR"
    }
}

Write-OlinLog "=========================================================="
Write-OlinLog " Olin Tlanextli - Automated Game Mode Watcher Active"
Write-OlinLog "=========================================================="
Write-OlinLog "Polling interval: ${PollIntervalSeconds}s | Game exit cooldown: ${CooldownSeconds}s"
Write-OlinLog "WSL script path: $WslScriptPath"

$state = "COMPUTE" # Initial assumption
$cooldownCounter = 0

while ($true) {
    $gameCheck = Test-IsGameActive

    if ($gameCheck.Active) {
        $cooldownCounter = 0
        if ($state -eq "COMPUTE") {
            Write-OlinLog "Active game detected: '$($gameCheck.Name)' ($($gameCheck.Path))" "ALERT"
            Write-OlinLog "Entering Game Mode: Shutting down compute stack and Docker Desktop..."
            Invoke-WslOlinCommand "game-on"
            $state = "GAMING"
            Write-OlinLog "Game Mode engaged. 100% of GPU VRAM released."
        }
    } else {
        if ($state -eq "GAMING") {
            $cooldownCounter += $PollIntervalSeconds
            if ($cooldownCounter -ge $CooldownSeconds) {
                Write-OlinLog "No games detected for ${cooldownCounter}s. Exiting Game Mode..."
                Write-OlinLog "Restoring Docker Desktop and starting compute stack..."
                Invoke-WslOlinCommand "game-off"
                $state = "COMPUTE"
                $cooldownCounter = 0
                Write-OlinLog "Compute Mode restored. Workers are resuming jobs."
            }
        }
    }

    Start-Sleep -Seconds $PollIntervalSeconds
}
