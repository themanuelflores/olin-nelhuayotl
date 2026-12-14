# Runbook: Onboarding an ARM64 Control Plane Node (`Olin Yacantli`)

This runbook conditions a **Raspberry Pi 5** (or comparable 64-bit ARM single-board computer) to serve as the always-on **Tier 3 Control Plane**.

---

## Prerequisites

1. 64-bit Linux OS flashed to NVMe SSD (Raspberry Pi OS 64-bit Lite or Ubuntu Server 24.04 ARM64).
2. Static DHCP lease or static LAN IP reserved on your router/Pi-hole mapped to `olin-yacantli.lan`.
3. Passwordless SSH key installed for your admin user.

---

## Step 1: Run the Conditioning Script

```bash
git clone https://github.com/<your-user>/olin-nelhuayotl.git ~/git/olin-nelhuayotl
cd ~/git/olin-nelhuayotl

# Preview changes safely first
./platforms/rpi5/bootstrap-rpi5.sh --dry-run

# Apply conditioning (preserves your existing physical OS hostname by default)
sudo ./platforms/rpi5/bootstrap-rpi5.sh
sudo reboot
```

---

## Step 2: Verify Kernel & Storage Conditioning

After reboot:

```bash
# Confirm memory cgroup controller is active
grep -E "memory|cpuset" /proc/cgroups

# Confirm swappiness tuning
sysctl vm.swappiness
```

---

## Step 3: Stage 1Password Connect, Headless `op` Auth, & Layered Authentik Blueprints

1. Copy your `1password-credentials.json` securely to `/opt/1password/1password-credentials.json` (`chmod 600`).
2. Configure headless `op` CLI authentication against your local Connect server by creating a gitignored `.envrc` (`chmod 600`) inside your private control repository:
   ```bash
   cat <<'EOF' > ~/git/olin-live/.envrc
   export OP_CONNECT_HOST="http://localhost:8080"
   export OP_CONNECT_TOKEN="<your-control-plane-connect-token>"
   EOF
   chmod 600 ~/git/olin-live/.envrc
   source ~/git/olin-live/.envrc
   op vault list
   ```
3. Sync the core public RBAC blueprints into `/opt/olin/blueprints/core/` and your private workload blueprints into `/opt/olin/blueprints/workloads/` (`bootstrap-rpi5.sh` sets admin ownership on `/opt/olin/blueprints` so non-root `rsync` works directly):
   ```bash
   rsync -av --delete ~/git/olin-nelhuayotl/config/blueprints/core/ /opt/olin/blueprints/core/
   rsync -av --delete ~/git/olin-live/blueprints/workloads/ /opt/olin/blueprints/workloads/
   ```
4. **If adopting pre-existing stateful containers (Strangler Fig cutover):** Before replacing a legacy stack, run the [Pre-Existing Stateful Data Sources & Volume Audit](node-conditioning-checklist.md#pre-existing-stateful-data-sources--volume-audit-strangler-fig-cutovers) to confirm PostgreSQL mounts directly at `/var/lib/postgresql/data` (not parent `/var/lib/postgresql`) and no live data resides in an anonymous Docker volume.
5. Start the modular control plane stacks (`bootstrap`, `core`, `observability` — each with an explicit top-level Compose `name:`) via `op run --no-masking --env-file=op.env -- docker compose -f ... up -d`.
6. Verify every layered Authentik blueprint applied cleanly (`successful`):
   ```bash
   docker exec authentik_server ak shell -c "
   from authentik.blueprints.models import BlueprintInstance
   for b in BlueprintInstance.objects.filter(path__regex=r'^(core|workloads)/').order_by('path'):
       print(f'{b.status:12s} {b.path}')
   "
   ```
7. If deploying downstream database-backed catalog services (such as MultiWikiServer / `tiddlywiki`), ensure their dedicated PostgreSQL role and database exist before starting those containers (avoiding Prisma `P1000` authentication failures).
8. Complete the [Node Conditioning Checklist](node-conditioning-checklist.md).
