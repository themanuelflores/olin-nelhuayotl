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

## Step 3: Stage 1Password Connect & Layered Authentik Blueprints

1. Copy your `1password-credentials.json` securely to `/opt/1password/1password-credentials.json` (`chmod 600`).
2. Sync the core public RBAC blueprints into `/opt/olin/blueprints/core/`:
   ```bash
   sudo cp ~/git/olin-nelhuayotl/config/blueprints/core/*.yaml /opt/olin/blueprints/core/
   ```
3. Sync your private workload blueprints (from `olin-live`) into `/opt/olin/blueprints/workloads/`.
4. Start the 1Password Connect and control plane services (via Dockhand/Compose or `k3s`).
5. Complete the [Node Conditioning Checklist](node-conditioning-checklist.md).
