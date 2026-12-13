# Node Conditioning Checklist & Universal Cluster Handshake

Every physical or virtual machine must pass the **Universal 3-Point Cluster Handshake** and its archetype-specific verification checks before taking its place in **Olin Nelhuayotl**.

![Olin Nelhuayotl Node Conditioning Playbooks](../diagrams/node-conditioning.svg)

---

## The Universal 3-Point Cluster Handshake

> **Physical Hostnames Stay Untouched:** You do **not** need to rename your existing machines to `olin-*`. The Nahuatl names (`Olin Yacantli`, `Olin Caxitl`, `Olin Tlanextli`, `Olin Chicahualiztli`) are **logical cluster roles** mapped via local DNS aliases (Pi-hole CNAME / A records) or directly in your private `olin-live` Terragrunt inputs (`hostname = "<existing-host-or-ip>"`).

| # | Check | Verification Command | Pass Criteria |
|---|---|---|---|
| **1** | **Stable LAN Reachability & Role Mapping** | `getent hosts ${OLIN_CONTROL_PLANE_HOST} ${OLIN_ARCHIVE_HOST}` | Machine has a static DHCP lease/IP and resolves the control plane and archive nodes (via existing hostnames, static IPs, or optional Pi-hole `olin-*.lan` CNAME aliases). |
| **2** | **SSH Public Key Trust** | `ssh -o BatchMode=yes ${OLIN_CONTROL_PLANE_HOST} true` | Passwordless SSH succeeds using the shared administrative key in `~/.ssh/authorized_keys`. |
| **3** | **1Password Secrets Reachability** | `curl -fsS http://${OLIN_CONTROL_PLANE_HOST}:8080/v1/health` | Returns HTTP `200` from the 1Password Connect API running on `Olin Yacantli`. |

---

## Per-Archetype Readiness Gates

### Tier 1: WSL2 RTX Compute (`Olin Tlanextli`)
* [ ] Ran `.\platforms\wsl\bootstrap-host.ps1` on Windows 11 host (`.wslconfig` created, Task Scheduler `OlinTlanextliGameWatcher` active).
* [ ] Ran `./platforms/wsl/bootstrap-wsl.sh` inside WSL2 (`game-on`, `game-off`, `docker-status`, `game-watcher` active).
* [ ] Exported `OLIN_TLANEXTLI_COMPOSE="$HOME/git/olin-live/stacks/olin-tlanextli-compute.compose.yml"` in WSL2 `~/.bashrc` before sourcing `platforms/wsl/docker_desktop_functions.sh` (auto-discovers `../op.env` or `../.env` for `op run` during `game-on`/`game-off`).
* [ ] `nvidia-smi` succeeds on both Windows host and WSL2 guest.
* [ ] `game-watcher status` reports `[COMPUTE]` when idle and releases 100% VRAM when a game launches.

### Tier 2: Linux Standard Compute (`Olin Chicahualiztli`)
* [ ] Ran `sudo ./platforms/linux/bootstrap-ubuntu.sh`.
* [ ] `docker run --rm --gpus all nvidia/cuda:12.0.0-base-ubuntu22.04 nvidia-smi` succeeds.
* [ ] TrueNAS NFS mount is mounted at `/mnt/olin/reproducible` and survives reboot (`_netdev,nofail`).

### Tier 3: ARM64 Control Plane (`Olin Yacantli`)
* [ ] Ran `sudo ./platforms/rpi5/bootstrap-rpi5.sh` and rebooted.
* [ ] `grep -q memory /proc/cgroups` confirms memory cgroups active.
* [ ] `/opt/1password/1password-credentials.json` is staged (`chmod 600`).
* [ ] `/opt/olin/blueprints/core` and `/opt/olin/blueprints/workloads` exist and are mounted into Authentik.

### Tier 4: TrueNAS SCALE Archive (`Olin Caxitl`)
* [ ] Ran `sudo ./platforms/truenas/bootstrap-datasets.sh` verifying the 3-tier `tank/` hierarchy (`persistent`, `reproducible`, `volatile`).
* [ ] 64-bit Linux `op` binary exists and is executable at `/mnt/tank/persistent/homelab/bin/op`.
* [ ] Ran `./platforms/truenas/minio-init-buckets.sh` confirming `olin-terraform-state` (versioned), `olin-simulations`, and `olin-engine-cache`.
