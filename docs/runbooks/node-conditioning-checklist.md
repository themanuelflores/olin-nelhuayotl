# Node Conditioning Checklist & Universal Cluster Handshake

Every physical or virtual machine must pass the **Universal Cluster Handshake** and its archetype-specific verification checks before taking its place in **Olin Nelhuayotl**.

![Olin Nelhuayotl Node Conditioning Playbooks](../diagrams/node-conditioning.svg)

---

## The Universal Cluster Handshake

> **Physical Hostnames Stay Untouched:** You do **not** need to rename your existing machines to `olin-*`. The Nahuatl names (`Olin Yacantli`, `Olin Caxitl`, `Olin Tlanextli`, `Olin Chicahualiztli`) are **logical cluster roles** mapped via local DNS aliases (Pi-hole CNAME / A records) or directly in your private `olin-live` Terragrunt inputs (`hostname = "<existing-host-or-ip>"`).

| # | Check | Verification Command | Pass Criteria |
|---|---|---|---|
| **1** | **Stable LAN Reachability & Role Mapping** | `getent hosts ${OLIN_CONTROL_PLANE_HOST} ${OLIN_ARCHIVE_HOST}` | Machine has a static DHCP lease/IP and resolves the control plane and archive nodes (via existing hostnames, static IPs, or optional Pi-hole aliases). |
| **2** | **SSH Public Key Trust** | `ssh -o BatchMode=yes ${OLIN_CONTROL_PLANE_HOST} true` | Passwordless SSH succeeds using the shared administrative key in `~/.ssh/authorized_keys`. |
| **3** | **1Password Connect API Health** | `curl -fsS http://${OLIN_CONTROL_PLANE_HOST}:8080/v1/health` | Returns HTTP `200` from the 1Password Connect API running on `Olin Yacantli`. |
| **4** | **Headless `op` CLI Authentication** | `source .envrc && op vault list` | `OP_CONNECT_HOST` (`http://localhost:8080` on `Olin Yacantli`, `http://${OLIN_CONTROL_PLANE_HOST}:8080` or HTTPS FQDN on remote Linux/WSL2 nodes) and `OP_CONNECT_TOKEN` are staged in a gitignored `.envrc` (`chmod 600`) so `op run --no-masking --env-file=op.env` never fails with `You are not currently signed in`. |

> **Split Compose Stack & Single-Label Hostname Hygiene:** Give every modular Compose stack an explicit top-level `name:` (e.g. `name: olin-yacantli-core`, `name: olin-tlanextli`) so split files inside `stacks/` never collide under the default `stacks` project name or falsely flag sibling containers as orphans. On user-defined Compose networks (especially under WSL2 Docker Desktop), map single-label control-plane hostnames in `extra_hosts` (`"${OLIN_CONTROL_PLANE_HOST}:${RAW_CONTROL_PLANE_IP}"`) because Docker's embedded `127.0.0.11` resolver does not append LAN search domains to dotless hostnames.

---

## Pre-Existing Stateful Data Sources & Volume Audit (Strangler Fig Cutovers)

When onboarding a node that **already runs live databases or stateful containers** (PostgreSQL, Weaviate, Redis, MinIO, Pi-hole, SQLite), audit every stateful container's actual runtime mounts **before** stopping or replacing it under a new Compose project name.

### 1. Beware the Image `VOLUME` Subdirectory Trap
Many official database images declare an internal `VOLUME` on a **subdirectory** (for example, `postgres:16` declares `VOLUME /var/lib/postgresql/data` with `PGDATA=/var/lib/postgresql/data`). If a legacy Compose file bind-mounted only the parent directory (`/opt/data/postgres:/var/lib/postgresql`), Docker silently allocated an **anonymous volume** at `/var/lib/postgresql/data` while leaving the host bind directory empty. Recreating the container under a new Compose project name then spawns a **brand-new empty anonymous volume** — causing missing database roles, regenerated OIDC secrets, and missing Authentik users.

### 2. Mandatory Pre-Cutover Mount Inspection
Run this read-only check on every pre-existing stateful container before touching its stack:

```bash
docker inspect <container-name> --format '{{range .Mounts}}{{.Type}} | {{.Name}} | {{.Source}} -> {{.Destination}}{{println}}{{end}}'
```

* **Pass:** Every stateful data path (`PGDATA`, Weaviate data, MinIO `/data`, etc.) appears as `bind` (or an explicitly named, externally declared Docker volume) at the **exact** destination path the image writes to — with **zero** unexpected `volume` rows bearing 64-character anonymous hex hashes.
* **Fail (anonymous volume detected):** Do **not** run `docker volume prune`. Follow the in-place adoption steps below.

### 3. Safe In-Place Anonymous-to-Bind-Mount Adoption
1. **Verify backups first:** Confirm a fresh logical backup (e.g., `pg_dumpall | gzip`) and/or ZFS snapshot exists off-host.
2. **Locate the active data volume** (for PostgreSQL, rank volumes by last write to `global/pg_control` and verify `PG_VERSION`):
   ```bash
   sudo sh -c 'for d in /var/lib/docker/volumes/*/_data; do
     if [ -f "$d/PG_VERSION" ]; then
       sz=$(du -sh "$d" | cut -f1)
       mt=$(stat -c "%y" "$d/global/pg_control" 2>/dev/null || stat -c "%y" "$d/PG_VERSION")
       printf "%s | PG %s | %6s | %s\n" "$mt" "$(cat "$d/PG_VERSION")" "$sz" "$d"
     fi
   done' | sort -r
   ```
3. **Stop dependent application and database containers cleanly** (`docker compose stop <app> <db>`).
4. **Copy (never move or delete)** the active volume into the target host bind directory so the original anonymous volume stays intact as a fallback copy:
   ```bash
   SRC=/var/lib/docker/volumes/<active-volume-hash>/_data
   DEST=/opt/olin/data/postgres/data   # must be empty before copying
   sudo cp -a "$SRC/." "$DEST/"
   sudo chown --reference="$SRC" "$DEST"
   sudo chmod 700 "$DEST"              # required by PostgreSQL PGDATA
   ```
5. **Pin the exact destination path in Compose** (e.g. `${PATH_DATA}/postgres/data:/var/lib/postgresql/data`), bring the stack up, and re-run `docker inspect` to confirm **only** the bind mount is attached.
6. **Restart downstream database clients** (e.g. MultiWikiServer, workers) so connection pools bind cleanly to the adopted store.

---

## Per-Archetype Readiness Gates

### Tier 1: WSL2 RTX Compute (`Olin Tlanextli`)
* [ ] Ran `.\platforms\wsl\bootstrap-host.ps1` on Windows 11 host (`.wslconfig` created, Task Scheduler `OlinTlanextliGameWatcher` active).
* [ ] Ran `./platforms/wsl/bootstrap-wsl.sh` inside WSL2 (`game-on`, `game-off`, `docker-status`, `game-watcher` active).
* [ ] Configured `OP_CONNECT_HOST` and `OP_CONNECT_TOKEN` in your private control repo's gitignored `.envrc` (`chmod 600`) and verified `op vault list`.
* [ ] Exported `OLIN_TLANEXTLI_COMPOSE="$HOME/git/olin-live/stacks/olin-tlanextli-compute.compose.yml"` in WSL2 `~/.bashrc` before sourcing `platforms/wsl/docker_desktop_functions.sh` (auto-discovers `../op.env` or `../.env` for `op run` during `game-on`/`game-off`).
* [ ] `nvidia-smi` succeeds on both Windows host and WSL2 guest.
* [ ] `docker-status` lists both infrastructure (`ollama`, AI gateway, `alloy`, `gpu-exporter`) and decoupled workload containers; `game-watcher status` reports `[COMPUTE]` when idle and releases 100% VRAM when a game launches.
* [ ] **AI Gateway Security Boundary:** Confirmed raw Ollama (`:11434`) is **NOT** exposed on any subdomain, reverse proxy, or Gateway API route — all external/cross-node LLM traffic enters exclusively through the OIDC-authenticated AI Gateway (`gateway.<domain>`), which calls `http://ollama:11434` over the private container network (remove host port `11434` once all internal callers migrate onto the gateway).

### Tier 2: Linux Standard Compute (`Olin Chicahualiztli`)
* [ ] Ran `sudo ./platforms/linux/bootstrap-ubuntu.sh`.
* [ ] Configured `OP_CONNECT_HOST` and `OP_CONNECT_TOKEN` in your private control repo's gitignored `.envrc` (`chmod 600`) and verified `op vault list`.
* [ ] `docker run --rm --gpus all nvidia/cuda:12.0.0-base-ubuntu22.04 nvidia-smi` succeeds.
* [ ] Verified no legacy non-RTX `ollama` or `gpu-preemption-daemon` container is scheduled on this node (LLM traffic routes to `Olin Tlanextli`).
* [ ] TrueNAS NFS mount is mounted at `/mnt/olin/reproducible` and survives reboot (`_netdev,nofail`).
* [ ] *(If joining `k3s` with `ufw` active)* Allowed Flannel VXLAN (`8472/udp`), kubelet (`10250/tcp`), MetalLB memberlist (`7946/tcp+udp`), and pod/service CIDRs (`10.42.0.0/16`, `10.43.0.0/16` for both `allow` and `route allow`) in `ufw`, applied standard NVIDIA node label `nvidia.com/gpu.present=true` in `/etc/rancher/k3s/config.yaml`, and raised kernel inotify limits (`/etc/sysctl.d/99-k8s-inotify.conf`: `fs.inotify.max_user_instances = 1024`, `fs.inotify.max_user_watches = 524288`) so `nvidia-device-plugin` and log shippers never hit `too many open files`.
* [ ] *(If running split-DNS in Pi-hole for a private OCI registry / custom domain)* Use direct local `A` records (not `CNAME`s pointing to single-label hostnames, which trigger `AAAA SERVFAIL` under Ubuntu `systemd-resolved`) and set `local=/<your-domain>/` in Pi-hole `misc.dnsmasq_lines` so `AAAA` lookups do not leak to public DNS.
* [ ] *(If migrating Syncthing or multi-pod GPU workloads into `k3s`)* Stage Syncthing's adopted `config/` directory **outside** the synced data directory (e.g., `/var/lib/olin/syncthing-config`) so Syncthing never indexes its own private keys/LevelDB, and set `nvidia_time_slicing_replicas > 1` in `modules/k8s-core-addons` when multiple pods share a single GPU.

### Tier 3: ARM64 Control Plane (`Olin Yacantli`)
* [ ] Ran `sudo ./platforms/rpi5/bootstrap-rpi5.sh` and rebooted.
* [ ] `grep -q memory /proc/cgroups` confirms memory cgroups active.
* [ ] `/opt/1password/1password-credentials.json` is staged (`chmod 600`), and `OP_CONNECT_HOST=http://localhost:8080` + `OP_CONNECT_TOKEN` are staged in gitignored `.envrc` (`chmod 600`).
* [ ] `/opt/olin/blueprints/core` and `/opt/olin/blueprints/workloads` are owned by the admin user (for non-root `rsync`), mounted read-only into Authentik, and verified via `ak shell` (every `core/` and `workloads/` blueprint reports `successful`; OAuth2 providers use Authentik's managed `scope-openid`, `scope-profile`, `scope-email` mappings; sequence-form `!Env` tags always provide two elements `[VAR, ""]`; M2M `client_credentials` providers include a least-privilege policy when app policies are bound).
* [ ] Pre-existing stateful containers (`postgres`, `weaviate`, `redis`) passed the [Volume Audit](#pre-existing-stateful-data-sources--volume-audit-strangler-fig-cutovers) (`postgres` bind-mounts directly to `/var/lib/postgresql/data` with zero anonymous volumes).
* [ ] PostgreSQL roles and databases required by downstream catalog services (e.g., `tiddlywiki` for MultiWikiServer in addition to `authentik`) exist in PostgreSQL before starting those services.
* [ ] **Role-Based Internal Subdomains & Split Front-Door (Optional Mode 3A):** Map non-HTTP TCP services (`pg.<domain>`, `redis.<domain>`, `otlp.<domain>`) to direct Pi-hole `A` records to eliminate single-label DNS quirks and decouple clients from physical hostnames. If managing Pi-hole v6 declaratively via OpenTofu (`barryw/pihole-v6`), enable `webserver.api.app_sudo = true` and raise `webserver.api.max_sessions = 64` (default `16` can exhaust during bulk imports). Keep Tier-0/archive HTTP domains behind NPM on `Olin Yacantli`; if deploying an in-cluster Kubernetes Gateway API + `cert-manager` (DNS-01) VIP for cluster workloads, confirm your private Tailnet subnet router advertises the LAN `/24` privately (never exposed to the public internet).

### Tier 4: TrueNAS SCALE Archive (`Olin Caxitl`)
* [ ] Confirmed appliance kernel `hostname` matches UI Global Configuration and `/etc/hosts` (eliminates `sudo: unable to resolve host` warnings).
* [ ] Ran `sudo ./platforms/truenas/bootstrap-datasets.sh` verifying the 3-tier `tank/` hierarchy (`persistent`, `reproducible`, `volatile`).
* [ ] 64-bit Linux `op` binary exists and is executable at `/mnt/tank/persistent/homelab/bin/op`.
* [ ] MinIO container has `restart: unless-stopped` and is healthy on port `9000`.
* [ ] Ran `./platforms/truenas/minio-init-buckets.sh` (automatically uses Docker `pgsty/mc:latest` on macOS/missing `mc` to avoid Apple Silicon `minio-mc` SIGSEGV and retired `minio/mc`) confirming `olin-terraform-state` (versioned), `olin-simulations`, `olin-engine-cache`, and `loki-chunks`.
* [ ] Operator workstation uses Terragrunt 1.x `root.hcl` convention (`terragrunt hcl format --check` passes) and adopted existing MinIO buckets via `terragrunt import`.
