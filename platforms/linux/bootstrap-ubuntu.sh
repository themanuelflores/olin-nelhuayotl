#!/usr/bin/env bash
# ==============================================================================
# Olin Nelhuayotl - Standard Linux Compute Conditioning (Olin Chicahualiztli)
# ==============================================================================
# Conditions a headless Ubuntu Linux (22.04/24.04 LTS) x86_64 machine with an
# NVIDIA GPU (e.g., GTX 1080 Ti / Pascal or standard CUDA card) to serve as a
# Tier 2 Standard Compute Node:
#   1. Optionally sets OS hostname ONLY if --hostname is explicitly provided
#      (by default, preserves the machine's existing physical hostname)
#   2. Installs headless NVIDIA server drivers & NVIDIA Container Toolkit
#   3. Configures Docker runtime for --gpus all passthrough
#   4. Adds a non-blocking TrueNAS SCALE NFS mount entry to /etc/fstab
#
# Usage:
#   sudo ./platforms/linux/bootstrap-ubuntu.sh \
#     [--hostname <optional-name>] \
#     [--nvidia-branch 535] \
#     [--nfs-server olin-caxitl.lan] \
#     [--nfs-export /mnt/tank/reproducible] \
#     [--nfs-mount /mnt/olin/reproducible] \
#     [--dry-run]
# ==============================================================================

set -euo pipefail

NODE_HOSTNAME=""
NVIDIA_BRANCH="535"
NFS_SERVER="${OLIN_ARCHIVE_HOST:-olin-caxitl.lan}"
NFS_EXPORT="/mnt/tank/reproducible"
NFS_MOUNT="/mnt/olin/reproducible"
DRY_RUN=false

while [ $# -gt 0 ]; do
    case "$1" in
        --hostname)      NODE_HOSTNAME="$2"; shift 2 ;;
        --nvidia-branch) NVIDIA_BRANCH="$2"; shift 2 ;;
        --nfs-server)    NFS_SERVER="$2"; shift 2 ;;
        --nfs-export)    NFS_EXPORT="$2"; shift 2 ;;
        --nfs-mount)     NFS_MOUNT="$2"; shift 2 ;;
        --dry-run)       DRY_RUN=true; shift ;;
        *)
            echo "Unknown option: $1" >&2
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
echo " Olin Nelhuayotl - Linux Compute Conditioning"
echo " Hostname: ${NODE_HOSTNAME:-$(hostname) (unchanged)} | Driver: nvidia-$NVIDIA_BRANCH"
echo " NFS: ${NFS_SERVER}:${NFS_EXPORT} -> ${NFS_MOUNT}"
echo "========================================================"

if [ "$DRY_RUN" = false ] && [ "$(id -u)" -ne 0 ]; then
    echo "Error: Run with sudo (or pass --dry-run to preview)." >&2
    exit 1
fi

# 1. Optional Hostname Override (disabled by default to preserve existing OS hostname)
if [ -n "$NODE_HOSTNAME" ] && command -v hostnamectl >/dev/null 2>&1; then
    echo "[1/4] Setting hostname to '$NODE_HOSTNAME'..."
    run_cmd hostnamectl set-hostname "$NODE_HOSTNAME"
else
    echo "[1/4] Preserving existing physical hostname '$(hostname)' (map role alias via DNS / olin-live)."
fi

# 2. Base Packages & Headless NVIDIA Driver
echo "[2/4] Installing base packages, NFS client, and NVIDIA headless driver (${NVIDIA_BRANCH})..."
run_cmd apt-get update
run_cmd apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    gnupg \
    nfs-common \
    "nvidia-headless-${NVIDIA_BRANCH}-server" \
    "nvidia-utils-${NVIDIA_BRANCH}-server"

# 3. NVIDIA Container Toolkit
echo "[3/4] Installing and configuring NVIDIA Container Toolkit..."
if [ "$DRY_RUN" = true ]; then
    echo "[DRY-RUN] Configure nvidia-container-toolkit apt repo, install package, and run nvidia-ctk runtime configure --runtime=docker"
else
    curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey \
        | gpg --dearmor --yes -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
    curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list \
        | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' \
        > /etc/apt/sources.list.d/nvidia-container-toolkit.list
    apt-get update
    apt-get install -y nvidia-container-toolkit
    if command -v docker >/dev/null 2>&1; then
        nvidia-ctk runtime configure --runtime=docker
        systemctl restart docker
    else
        echo "Notice: Docker not installed yet. Re-run 'nvidia-ctk runtime configure --runtime=docker' after installing Docker."
    fi
fi

# 4. Non-Blocking NFS Mount to Archive Node (Olin Caxitl)
echo "[4/4] Configuring non-blocking NFS mount in /etc/fstab..."
run_cmd mkdir -p "$NFS_MOUNT"
FSTAB_LINE="${NFS_SERVER}:${NFS_EXPORT} ${NFS_MOUNT} nfs4 _netdev,auto,nofail,timeo=14,intr 0 0"
if [ "$DRY_RUN" = true ]; then
    echo "[DRY-RUN] Ensure line in /etc/fstab: $FSTAB_LINE"
else
    if ! grep -qF "${NFS_SERVER}:${NFS_EXPORT}" /etc/fstab; then
        printf "\n# Managed by Olin Nelhuayotl\n%s\n" "$FSTAB_LINE" >> /etc/fstab
        echo "  Added NFS entry to /etc/fstab."
    else
        echo "  NFS entry for ${NFS_SERVER}:${NFS_EXPORT} already exists in /etc/fstab."
    fi
    mount "$NFS_MOUNT" || echo "  Notice: Could not mount immediately (verify TrueNAS NFS export permissions)."
fi

echo ""
echo "========================================================"
echo " Linux Compute Conditioning Complete"
echo " Verify GPU passthrough after reboot:"
echo "   docker run --rm --gpus all nvidia/cuda:12.0.0-base-ubuntu22.04 nvidia-smi"
echo "========================================================"
