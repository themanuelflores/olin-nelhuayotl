#!/usr/bin/env bash
# ==============================================================================
# Olin Nelhuayotl - ARM64 Control Plane Conditioning Script (Olin Yacantli)
# ==============================================================================
# Conditions a Raspberry Pi 5 (64-bit Raspberry Pi OS Lite or Ubuntu Server ARM64)
# to serve as the always-on Tier 3 Control Plane:
#   1. Optionally sets OS hostname ONLY if --hostname is explicitly provided
#      (by default, preserves the machine's existing physical hostname)
#   2. Enables PCIe Gen 3 for NVMe boot/storage speedups (if Pi firmware present)
#   3. Enables memory cgroups in kernel cmdline for Docker/k3s metrics & limits
#   4. Tunes vm.swappiness=10 to minimize NVMe/microSD wear
#   5. Prepares /opt/1password (chmod 700) and /opt/olin/blueprints/{core,workloads}
#
# Usage:
#   sudo ./platforms/rpi5/bootstrap-rpi5.sh [--hostname <optional-name>] [--dry-run]
# ==============================================================================

set -euo pipefail

NODE_HOSTNAME=""
DRY_RUN=false

while [ $# -gt 0 ]; do
    case "$1" in
        --hostname)
            NODE_HOSTNAME="$2"
            shift 2
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        *)
            echo "Unknown option: $1" >&2
            echo "Usage: $0 [--hostname <name>] [--dry-run]" >&2
            exit 1
            ;;
    esac
done

run_cmd() {
    if [ "$DRY_RUN" = true ]; then
        echo "[DRY-RUN] $*"
    else
        "$@"
    fi
}

echo "========================================================"
echo " Olin Nelhuayotl - ARM64 Control Plane Conditioning"
echo " Hostname: ${NODE_HOSTNAME:-$(hostname) (unchanged)} | Dry-run: $DRY_RUN"
echo "========================================================"

if [ "$DRY_RUN" = false ] && [ "$(id -u)" -ne 0 ]; then
    echo "Error: Run this script with sudo (or pass --dry-run to preview)." >&2
    exit 1
fi

# 1. Architecture check
ARCH="$(uname -m)"
if [ "$ARCH" != "aarch64" ] && [ "$ARCH" != "arm64" ]; then
    echo "Notice: Detected architecture '$ARCH' (expected aarch64/arm64 for Raspberry Pi 5)."
fi

# 2. Optional Hostname Override (disabled by default to preserve existing OS hostname)
if [ -n "$NODE_HOSTNAME" ] && command -v hostnamectl >/dev/null 2>&1; then
    echo "[1/5] Setting hostname to '$NODE_HOSTNAME'..."
    run_cmd hostnamectl set-hostname "$NODE_HOSTNAME"
else
    echo "[1/5] Preserving existing physical hostname '$(hostname)' (map role alias via DNS / olin-live)."
fi

# 3. PCIe Gen 3 NVMe Tuning (Raspberry Pi firmware)
BOOT_CONFIG=""
if [ -f "/boot/firmware/config.txt" ]; then
    BOOT_CONFIG="/boot/firmware/config.txt"
elif [ -f "/boot/config.txt" ]; then
    BOOT_CONFIG="/boot/config.txt"
fi

if [ -n "$BOOT_CONFIG" ]; then
    echo "[2/5] Checking PCIe Gen 3 overlay in $BOOT_CONFIG..."
    if ! grep -q "^dtparam=pciex1_gen=3" "$BOOT_CONFIG"; then
        if [ "$DRY_RUN" = true ]; then
            echo "[DRY-RUN] Append 'dtparam=pciex1_gen=3' to $BOOT_CONFIG"
        else
            printf "\n# Olin Nelhuayotl: Unlock PCIe Gen 3 NVMe throughput\ndtparam=pciex1_gen=3\n" >> "$BOOT_CONFIG"
            echo "  Added dtparam=pciex1_gen=3 (reboot required to activate)."
        fi
    else
        echo "  dtparam=pciex1_gen=3 already configured."
    fi
else
    echo "[2/5] Raspberry Pi boot config.txt not found; skipping PCIe overlay."
fi

# 4. Kernel Cgroups for Docker / k3s Memory Accounting
CMDLINE_FILE=""
if [ -f "/boot/firmware/cmdline.txt" ]; then
    CMDLINE_FILE="/boot/firmware/cmdline.txt"
elif [ -f "/boot/cmdline.txt" ]; then
    CMDLINE_FILE="/boot/cmdline.txt"
fi

if [ -n "$CMDLINE_FILE" ]; then
    echo "[3/5] Checking memory cgroup flags in $CMDLINE_FILE..."
    CGROUP_FLAGS="cgroup_enable=cpuset cgroup_enable=memory cgroup_memory=1"
    if ! grep -q "cgroup_enable=memory" "$CMDLINE_FILE"; then
        if [ "$DRY_RUN" = true ]; then
            echo "[DRY-RUN] Append '$CGROUP_FLAGS' to $CMDLINE_FILE"
        else
            cp "$CMDLINE_FILE" "${CMDLINE_FILE}.bak.$(date +%Y%m%d%H%M%S)"
            sed -i "1s|\$| ${CGROUP_FLAGS}|" "$CMDLINE_FILE"
            echo "  Enabled memory cgroups (reboot required to activate)."
        fi
    else
        echo "  Memory cgroup flags already present."
    fi
else
    echo "[3/5] Kernel cmdline.txt not found; ensure cgroups v2 memory controller is enabled."
fi

# 5. Swap & Kernel VM Tuning
SYSCTL_FILE="/etc/sysctl.d/99-olin-yacantli.conf"
echo "[4/5] Applying storage-friendly sysctl tuning ($SYSCTL_FILE)..."
if [ "$DRY_RUN" = true ]; then
    echo "[DRY-RUN] Write vm.swappiness=10 to $SYSCTL_FILE and run sysctl --system"
else
    cat <<'EOF' > "$SYSCTL_FILE"
# Managed by Olin Nelhuayotl (Olin Yacantli Control Plane)
vm.swappiness = 10
net.ipv4.ip_forward = 1
EOF
    sysctl --system >/dev/null
fi

# 6. Prepare 1Password Connect & Layered Authentik Blueprint Directories
echo "[5/5] Creating control-plane directories..."
run_cmd mkdir -p /opt/1password /opt/olin/blueprints/core /opt/olin/blueprints/workloads
run_cmd chmod 700 /opt/1password
if [ -n "${SUDO_USER:-}" ] && [ "${SUDO_USER}" != "root" ]; then
    run_cmd chown -R "${SUDO_USER}:${SUDO_USER}" /opt/olin/blueprints
fi

echo ""
echo "========================================================"
echo " Olin Yacantli Conditioning Complete"
echo " Next steps:"
echo "   1. Reboot if config.txt or cmdline.txt was modified."
echo "   2. Place 1password-credentials.json in /opt/1password/ (chmod 600)."
echo "   3. Configure OP_CONNECT_HOST=http://localhost:8080 and OP_CONNECT_TOKEN"
echo "      in your private control repo's gitignored .envrc (chmod 600) and verify 'op vault list'."
echo "   4. Verify cluster handshake: docs/runbooks/node-conditioning-checklist.md"
echo "========================================================"
