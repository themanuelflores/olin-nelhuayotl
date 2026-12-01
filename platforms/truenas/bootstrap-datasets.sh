#!/usr/bin/env bash
# ==============================================================================
# Olin Nelhuayotl - TrueNAS SCALE Archive Conditioning (Olin Caxitl)
# ==============================================================================
# Idempotently verifies and codifies the established 3-tier ZFS dataset
# hierarchy on TrueNAS SCALE (default pool: tank) and stages the standalone
# 64-bit Linux 1Password CLI (`op`) binary for Dockhand zero-Dockerfile
# secret injection.
#
# Tier 1: <pool>/persistent/   (External replication required)
# Tier 2: <pool>/reproducible/ (High-capacity regenerable data & LLM weights)
# Tier 3: <pool>/volatile/     (Ephemeral scratch space)
#
# Usage:
#   sudo ./platforms/truenas/bootstrap-datasets.sh [--pool tank] [--op-version 2.30.0] [--dry-run]
# ==============================================================================

set -euo pipefail

POOL_NAME="tank"
OP_VERSION="2.30.0"
DRY_RUN=false

while [ $# -gt 0 ]; do
    case "$1" in
        --pool)       POOL_NAME="$2"; shift 2 ;;
        --op-version) OP_VERSION="$2"; shift 2 ;;
        --dry-run)    DRY_RUN=true; shift ;;
        *)
            echo "Unknown option: $1" >&2
            echo "Usage: $0 [--pool <zfs_pool>] [--op-version <semver>] [--dry-run]" >&2
            exit 1
            ;;
    esac
done

ensure_dataset() {
    local dataset="$1"
    shift
    if [ "$DRY_RUN" = true ]; then
        echo "[DRY-RUN] zfs create -p $* $dataset"
        return 0
    fi

    if zfs list -H -o name "$dataset" >/dev/null 2>&1; then
        echo "  [OK] Exists: $dataset"
    else
        echo "  [CREATE] $dataset ($*)"
        zfs create -p "$@" "$dataset"
    fi
}

echo "========================================================"
echo " Olin Nelhuayotl - TrueNAS SCALE Dataset Conditioning"
echo " Pool: $POOL_NAME | op CLI: v$OP_VERSION | Dry-run: $DRY_RUN"
echo "========================================================"

if [ "$DRY_RUN" = false ] && ! command -v zfs >/dev/null 2>&1; then
    echo "Error: 'zfs' command not found. Execute this script on TrueNAS SCALE (or use --dry-run)." >&2
    exit 1
fi

echo "[1/4] Verifying Tier 1: ${POOL_NAME}/persistent (Must Replicate Externally)..."
ensure_dataset "${POOL_NAME}/persistent"
ensure_dataset "${POOL_NAME}/persistent/app_data"
ensure_dataset "${POOL_NAME}/persistent/homelab"
ensure_dataset "${POOL_NAME}/persistent/homelab/bin"
ensure_dataset "${POOL_NAME}/persistent/homelab/dockhand"
ensure_dataset "${POOL_NAME}/persistent/homelab/dockhand/data"
ensure_dataset "${POOL_NAME}/persistent/homelab/dockhand/stacks"
ensure_dataset "${POOL_NAME}/persistent/db_postgres_16k" -o recordsize=16K
ensure_dataset "${POOL_NAME}/persistent/db_influx_64k" -o recordsize=64K
ensure_dataset "${POOL_NAME}/persistent/docs" -o compression=zstd
ensure_dataset "${POOL_NAME}/persistent/logs_archive" -o compression=gzip-9
ensure_dataset "${POOL_NAME}/persistent/media" -o recordsize=1M

echo "[2/4] Verifying Tier 2: ${POOL_NAME}/reproducible (Large Data & Caches)..."
ensure_dataset "${POOL_NAME}/reproducible"
ensure_dataset "${POOL_NAME}/reproducible/sim_ocean_veros" -o recordsize=1M
ensure_dataset "${POOL_NAME}/reproducible/models_llm" -o recordsize=1M
ensure_dataset "${POOL_NAME}/reproducible/dataset_common_crawl"

echo "[3/4] Verifying Tier 3: ${POOL_NAME}/volatile (Scratch Space)..."
ensure_dataset "${POOL_NAME}/volatile"
ensure_dataset "${POOL_NAME}/volatile/scratch_render" -o compression=off
ensure_dataset "${POOL_NAME}/volatile/tmp_downloads"
ensure_dataset "${POOL_NAME}/volatile/test_sandbox_python"

# 4. Stage 1Password CLI (`op`) Binary for Dockhand Host-Path Mounting
OP_BIN_DIR="/mnt/${POOL_NAME}/persistent/homelab/bin"
OP_BIN_PATH="${OP_BIN_DIR}/op"
OP_URL="https://cache.agilebits.com/dist/1P/op2/pkg/v${OP_VERSION}/op_linux_amd64_v${OP_VERSION}.zip"

echo "[4/4] Checking 1Password CLI binary at ${OP_BIN_PATH}..."
if [ "$DRY_RUN" = true ]; then
    echo "[DRY-RUN] Download ${OP_URL} and extract 'op' to ${OP_BIN_PATH}"
else
    mkdir -p "$OP_BIN_DIR"
    if [ -x "$OP_BIN_PATH" ]; then
        echo "  [OK] Existing op binary detected: $("$OP_BIN_PATH" --version 2>/dev/null || echo 'installed')"
    else
        tmp_dir="$(mktemp -d)"
        trap 'rm -rf "$tmp_dir"' EXIT
        curl -fsSL -o "${tmp_dir}/op.zip" "$OP_URL"
        unzip -q -o "${tmp_dir}/op.zip" op -d "$tmp_dir"
        mv "${tmp_dir}/op" "$OP_BIN_PATH"
        chmod 755 "$OP_BIN_PATH"
        echo "  [INSTALLED] 1Password CLI staged at ${OP_BIN_PATH}"
    fi
fi

echo ""
echo "========================================================"
echo " TrueNAS SCALE Conditioning Complete"
echo " Next: Initialize MinIO buckets via ./platforms/truenas/minio-init-buckets.sh"
echo "========================================================"
