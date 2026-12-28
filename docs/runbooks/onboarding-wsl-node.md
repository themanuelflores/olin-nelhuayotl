# Runbook: Onboarding a Windows 11 / WSL2 Compute Node (`Olin Tlanextli`)

This runbook conditions a dual-purpose Windows 11 gaming workstation equipped with a modern NVIDIA RTX GPU to operate as a **Tier 1 Preemptible Compute Node**.

---

## Prerequisites

1. Windows 11 with **WSL2** installed (`wsl --install -d Ubuntu`) and updated (`wsl --update`).
2. Latest **NVIDIA Game Ready or Studio Driver** installed on Windows (do **not** install a separate Linux display driver inside WSL2).
3. **Docker Desktop** installed with **WSL2 backend** enabled for your target Linux distribution.

---

## Step 1: Condition the Windows 11 Host

Open **PowerShell** in your Windows checkout of `olin-nelhuayotl` and run:

```powershell
.\platforms\wsl\bootstrap-host.ps1 -MemoryGB 24 -Processors 12 -SwapGB 8
```

This script:
1. Verifies `nvidia-smi.exe` on Windows.
2. Creates `%USERPROFILE%\.wslconfig` to bound WSL2 RAM/CPU consumption.
3. Stages `auto_game_mode_watcher.ps1` into `%USERPROFILE%\.olin\` (local NTFS disk, bypassing WSL UNC path limitations) and registers the `OlinTlanextliGameWatcher` Scheduled Task.

If `.wslconfig` was newly created or updated, restart WSL2 from PowerShell:
```powershell
wsl --shutdown
```

---

## Step 2: Condition the WSL2 Guest Distribution

Inside your WSL2 Ubuntu terminal:

```bash
cd ~/git/olin-nelhuayotl
./platforms/wsl/bootstrap-wsl.sh
source ~/.bashrc
```

If you skipped Task Scheduler registration during Step 1, you can also register or manage it directly from WSL2 at any time:

```bash
./platforms/wsl/bootstrap-wsl.sh --install-watcher
game-watcher status
```

---

## Step 3: Configure Headless `op` Auth & Private Stack Binding

1. **Headless 1Password Connect Auth (Required in WSL2):** Inside your private control repository (`~/git/olin-live`), stage a gitignored `.envrc` (`chmod 600`) pointing `op` to `Olin Yacantli`'s 1Password Connect API so `op run` and `game-on`/`game-off` work without interactive sign-in:
   ```bash
   cat <<'EOF' > "$HOME/git/olin-live/.envrc"
   export OP_CONNECT_HOST="http://olin-yacantli.lan:8080"
   export OP_CONNECT_TOKEN="<your-wsl-connect-token>"
   EOF
   chmod 600 "$HOME/git/olin-live/.envrc"
   source "$HOME/git/olin-live/.envrc"
   op vault list
   ```

2. **Private Stack Binding:** In your WSL2 `~/.bashrc` (placed **before** sourcing `platforms/wsl/docker_desktop_functions.sh`), point the preemption controls to your private control repository's compute stack (or Kubernetes node). `docker_desktop_functions.sh` automatically discovers `op.env` (or `.env`) in the parent directory of the compose file when running `op run` during `game-on`/`game-off`:

```bash
# Tier 1 Reference Model (Docker Compose / Dockhand)
export OLIN_ORCHESTRATOR="compose"
export OLIN_TLANEXTLI_COMPOSE="$HOME/git/olin-live/stacks/olin-tlanextli-compute.compose.yml"

# Tier 2 Target Model (Kubernetes / k3s)
# export OLIN_ORCHESTRATOR="k3s"
# export OLIN_K8S_NODE_NAME="olin-tlanextli"
```

> **Security Boundary (Ollama Isolation):** Never expose raw Ollama (`:11434`) on a subdomain, reverse proxy, or Gateway API route. All client and cross-node LLM traffic must traverse your OIDC-authenticated AI Gateway (`gateway.<domain>`), which talks to `http://ollama:11434` over the private Docker Compose bridge network. Remove host port `11434:11434` once all internal workloads call the authenticated gateway exclusively.

---

## Step 4: Verify Preemption Behavior

1. Run `docker-status` to confirm compute containers are running.
2. Run `game-on` manually and confirm:
   * Compute containers stop gracefully.
   * `Docker Desktop.exe` terminates.
   * `nvidia-smi` shows 0 MB used by WSL2/Docker processes.
3. Run `game-off` and confirm Docker Desktop restarts and compute containers come back online.
4. Complete the [Node Conditioning Checklist](node-conditioning-checklist.md).
