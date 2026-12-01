<#
.SYNOPSIS
    Olin Nelhuayotl - Scheduled Task Installer for Olin Tlanextli Game Watcher
.DESCRIPTION
    Registers (or unregisters) the automated game watcher (auto_game_mode_watcher.ps1)
    as a Windows Scheduled Task that starts silently in the background at user logon.

    Copies the watcher script to $env:USERPROFILE\.olin\ so it executes reliably
    from the local Windows drive (C:) rather than over network/WSL UNC paths.

.PARAMETER Uninstall
    Removes the Scheduled Task from Windows Task Scheduler and removes staged scripts.

.PARAMETER Status
    Displays the current operational state and last run result of the task.

.PARAMETER NoStart
    Registers the task without starting it immediately.

.EXAMPLE
    .\register_game_watcher_task.ps1
    .\register_game_watcher_task.ps1 -Status
    .\register_game_watcher_task.ps1 -Uninstall
#>

[CmdletBinding()]
param(
    [switch]$Uninstall,
    [switch]$Status,
    [switch]$NoStart
)

# Force UTF-8 output encoding to prevent mojibake over SSH and WSL interop
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.Encoding]::UTF8
} catch {}

$TaskName = "OlinTlanextliGameWatcher"

function Write-OlinMsg {
    param([string]$Text, [string]$Color = "Cyan")
    Write-Host "[Olin Tlanextli] $Text" -ForegroundColor $Color
}

# 1. Resolve Local Staging Directory on Windows C: Drive
$TargetDir = Join-Path $env:USERPROFILE ".olin"
$InstalledWatcher = Join-Path $TargetDir "auto_game_mode_watcher.ps1"

# 2. Status Check
if ($Status) {
    Write-OlinMsg "Checking status of scheduled task '$TaskName'..."
    $task = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    if ($task) {
        $taskInfo = Get-ScheduledTaskInfo -TaskName $TaskName
        Write-Host "--------------------------------------------------------" -ForegroundColor Gray
        Write-Host "Task Name:        $($task.TaskName)"
        Write-Host "Task State:       $($task.State)"
        Write-Host "Last Run Time:    $($taskInfo.LastRunTime)"
        Write-Host "Last Task Result: $($taskInfo.LastTaskResult)"
        Write-Host "Target Action:    $($task.Actions[0].Arguments)"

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

        $activeGames = @()
        try {
            $procs = Get-Process -ErrorAction SilentlyContinue | Where-Object {
                $_.Path -and ($ExcludedProcessNames -notcontains $_.ProcessName.ToLower())
            }
            foreach ($proc in $procs) {
                foreach ($pattern in $GameDirectoryPatterns) {
                    if ($proc.Path -like $pattern) {
                        $activeGames += $proc
                        break
                    }
                }
            }
        } catch {}

        Write-Host ""
        if ($activeGames.Count -gt 0) {
            Write-Host "Game Status:      [GAMING] Active Game Detected ($($activeGames.Count) running)" -ForegroundColor Red
            foreach ($g in $activeGames) {
                Write-Host "   - Process:     $($g.ProcessName) (PID: $($g.Id))" -ForegroundColor Yellow
                Write-Host "     Path:        $($g.Path)" -ForegroundColor Gray
            }
            Write-Host "Expected Mode:    GAMING (Docker Desktop stopped, 100% VRAM released)" -ForegroundColor Yellow
        } else {
            Write-Host "Game Status:      [COMPUTE] No Game Running (Idle)" -ForegroundColor Green
            Write-Host "Expected Mode:    COMPUTE (Docker Desktop online, compute workloads active)" -ForegroundColor Cyan
        }
        Write-Host "--------------------------------------------------------" -ForegroundColor Gray
    } else {
        Write-OlinMsg "Task '$TaskName' is NOT currently registered." "Yellow"
    }
    exit 0
}

# 3. Uninstallation
if ($Uninstall) {
    Write-OlinMsg "Unregistering scheduled task '$TaskName'..." "Yellow"
    $existing = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    if ($existing) {
        Stop-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
        try {
            Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction Stop
            Write-OlinMsg "Successfully removed '$TaskName' from Windows Task Scheduler." "Green"
        } catch {
            Write-OlinMsg "Could not remove task (Access is denied):" "Yellow"
            Write-Host "   This task was originally created with Administrator privileges." -ForegroundColor Yellow
            Write-Host "   Run PowerShell as Administrator and execute:" -ForegroundColor Gray
            Write-Host "   Unregister-ScheduledTask -TaskName '$TaskName' -Confirm:`$false" -ForegroundColor Cyan
        }
    } else {
        Write-OlinMsg "Task '$TaskName' does not exist; nothing to remove." "Gray"
    }

    if (Test-Path $InstalledWatcher) {
        Remove-Item $InstalledWatcher -Force -ErrorAction SilentlyContinue
        Write-OlinMsg "Removed staged watcher script from: $InstalledWatcher" "Gray"
    }
    exit 0
}

# 4. Locate Source Watcher Script
$SourceDir = $PSScriptRoot
if (-not $SourceDir) {
    $SourceDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
}
if (-not $SourceDir) {
    $SourceDir = (Get-Location).Path
}

$SourceWatcher = Join-Path $SourceDir "auto_game_mode_watcher.ps1"

if (-not (Test-Path $SourceWatcher)) {
    if (Test-Path $InstalledWatcher) {
        $SourceWatcher = $InstalledWatcher
    } else {
        Write-OlinMsg "Error: Could not locate 'auto_game_mode_watcher.ps1' at:" "Red"
        Write-Host "   $SourceWatcher" -ForegroundColor Red
        exit 1
    }
}

# 5. Stage Script to Local Windows Disk ($env:USERPROFILE\.olin\)
if ($SourceWatcher -ne $InstalledWatcher) {
    if (-not (Test-Path $TargetDir)) {
        New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
    }
    Copy-Item -Path $SourceWatcher -Destination $InstalledWatcher -Force
    Write-OlinMsg "Staged watcher to local Windows path: $InstalledWatcher" "Green"
}

# 6. Build Scheduled Task Definition
Write-OlinMsg "Configuring Scheduled Task definition for user: $env:USERNAME..."

$Action = New-ScheduledTaskAction `
    -Execute "powershell.exe" `
    -Argument "-WindowStyle Hidden -ExecutionPolicy Bypass -NoProfile -File `"$InstalledWatcher`""

$Trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME

$Settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit ([TimeSpan]::Zero) `
    -RestartCount 3 `
    -RestartInterval (New-TimeSpan -Minutes 1)

$Principal = New-ScheduledTaskPrincipal `
    -UserId $env:USERNAME `
    -LogonType Interactive `
    -RunLevel Limited

# 7. Register Task
try {
    $existing = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    $needsRecreate = $true

    if ($existing) {
        Write-OlinMsg "Existing scheduled task '$TaskName' found." "Yellow"
        try {
            Stop-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
            Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction Stop
        } catch {
            Write-OlinMsg "Notice: Task was originally registered with Administrator privileges." "Yellow"
            Write-OlinMsg "Task definition is active and points to: $InstalledWatcher" "Cyan"
            $needsRecreate = $false
        }
    }

    if ($needsRecreate) {
        Register-ScheduledTask `
            -TaskName $TaskName `
            -Action $Action `
            -Trigger $Trigger `
            -Settings $Settings `
            -Principal $Principal `
            -Description "Automates Olin Tlanextli compute spin-up and shut-down for gaming" `
            -ErrorAction Stop | Out-Null

        Write-OlinMsg "Successfully registered '$TaskName' in Windows Task Scheduler." "Green"
    } else {
        Write-OlinMsg "Script updated on disk at: $InstalledWatcher" "Green"
        Write-OlinMsg "Windows Task Scheduler is already targeting this file." "Green"
    }

    if (-not $NoStart) {
        Write-OlinMsg "Starting task immediately..." "Cyan"
        Start-ScheduledTask -TaskName $TaskName
        Start-Sleep -Seconds 1
        $currentTask = Get-ScheduledTask -TaskName $TaskName
        Write-OlinMsg "Current Task State: $($currentTask.State)" "Green"
    }

    Write-Host ""
    Write-Host "========================================================" -ForegroundColor Gray
    Write-Host " Operational Notes:" -ForegroundColor Cyan
    Write-Host " - The task runs silently in the background at logon."
    Write-Host " - Target: $InstalledWatcher"
    Write-Host " - Check status:  .\register_game_watcher_task.ps1 -Status"
    Write-Host " - Stop/remove:   .\register_game_watcher_task.ps1 -Uninstall"
    Write-Host "========================================================" -ForegroundColor Gray

} catch {
    Write-OlinMsg "Failed to register Scheduled Task: $_" "Red"
    exit 1
}
