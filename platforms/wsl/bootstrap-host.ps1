<#
.SYNOPSIS
    Olin Nelhuayotl - Windows 11 Host Conditioning Script (Olin Tlanextli)
.DESCRIPTION
    Conditions a Windows 11 workstation to serve as a Tier 1 preemptible RTX compute
    node bridging workloads into WSL2:
      1. Verifies NVIDIA host driver & nvidia-smi availability.
      2. Provisions/verifies %USERPROFILE%\.wslconfig with bounded RAM, CPU, and swap.
      3. Stages and registers the automated game mode preemption watcher in Task Scheduler.

.PARAMETER MemoryGB
    Maximum RAM allocated to the WSL2 VM (default: 24).
.PARAMETER Processors
    Maximum vCPUs allocated to the WSL2 VM (default: 12).
.PARAMETER SwapGB
    Maximum swap allocated to the WSL2 VM (default: 8).
.PARAMETER ForceWslConfig
    Overwrite an existing .wslconfig file (a timestamped backup is created first).
.PARAMETER SkipWatcher
    Skip Task Scheduler registration of the automated game watcher.

.EXAMPLE
    .\bootstrap-host.ps1 -MemoryGB 24 -Processors 12
#>

[CmdletBinding()]
param(
    [int]$MemoryGB = 24,
    [int]$Processors = 12,
    [int]$SwapGB = 8,
    [switch]$ForceWslConfig,
    [switch]$SkipWatcher
)

try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.Encoding]::UTF8
} catch {}

function Write-Step {
    param([string]$Message, [string]$Color = "Cyan")
    Write-Host "[Olin Tlanextli Host] $Message" -ForegroundColor $Color
}

Write-Step "========================================================"
Write-Step " Conditioning Windows 11 Host for Olin Nelhuayotl"
Write-Step "========================================================"

# 1. Verify NVIDIA Host Driver
Write-Step "Checking NVIDIA host driver (nvidia-smi)..."
$nvidiaSmi = Get-Command "nvidia-smi.exe" -ErrorAction SilentlyContinue
if ($nvidiaSmi) {
    & nvidia-smi.exe --query-gpu=name,memory.total,driver_version --format=csv,noheader
    Write-Step "NVIDIA host driver verified." "Green"
} else {
    Write-Step "Warning: nvidia-smi.exe not found on PATH. Install NVIDIA Game Ready or Studio drivers for WSL2 CUDA passthrough." "Yellow"
}

# 2. Verify WSL2 Installation
Write-Step "Checking WSL2 installation..."
$wslCmd = Get-Command "wsl.exe" -ErrorAction SilentlyContinue
if (-not $wslCmd) {
    Write-Step "Error: wsl.exe not found. Run 'wsl --install' from an elevated prompt first." "Red"
    exit 1
}

# 3. Provision .wslconfig (Idempotent)
$wslConfigPath = Join-Path $env:USERPROFILE ".wslconfig"
$desiredConfig = @"
# Managed by Olin Nelhuayotl (Olin Tlanextli Host Conditioning)
[wsl2]
memory=${MemoryGB}GB
processors=${Processors}
swap=${SwapGB}GB
localhostForwarding=true
"@

if ((Test-Path $wslConfigPath) -and (-not $ForceWslConfig)) {
    Write-Step "Existing .wslconfig detected at $wslConfigPath (use -ForceWslConfig to overwrite)." "Yellow"
} else {
    if (Test-Path $wslConfigPath) {
        $backupPath = "$wslConfigPath.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Copy-Item -Path $wslConfigPath -Destination $backupPath -Force
        Write-Step "Backed up existing .wslconfig to: $backupPath" "Gray"
    }
    Set-Content -Path $wslConfigPath -Value $desiredConfig -Encoding UTF8
    Write-Step "Wrote bounded WSL2 resource configuration to $wslConfigPath." "Green"
    Write-Step "Note: Run 'wsl --shutdown' to apply updated .wslconfig limits." "Yellow"
}

# 4. Register Automated Game Mode Watcher
if (-not $SkipWatcher) {
    $installerPath = Join-Path $PSScriptRoot "register_game_watcher_task.ps1"
    if (Test-Path $installerPath) {
        Write-Step "Registering Automated Game Mode Watcher in Windows Task Scheduler..."
        & $installerPath
    } else {
        Write-Step "Warning: register_game_watcher_task.ps1 not found alongside this script." "Yellow"
    }
} else {
    Write-Step "Skipping game watcher registration (-SkipWatcher specified)." "Gray"
}

Write-Step "Windows 11 host conditioning complete." "Green"
