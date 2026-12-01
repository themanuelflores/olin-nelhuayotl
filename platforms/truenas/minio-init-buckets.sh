#!/usr/bin/env bash
# ==============================================================================
# Olin Nelhuayotl - TrueNAS MinIO S3 Bucket Initialization (Olin Caxitl)
# ==============================================================================
# Idempotently initializes the core S3 buckets on TrueNAS MinIO:
#   - olin-terraform-state : Versioned remote state backend for OpenTofu/Terragrunt
#   - olin-simulations     : Zero-payload Celery artifact exchange bucket
#   - olin-engine-cache    : Shared Unreal DDC / Godot asset cache bucket
#
# Prerequisites:
#   - MinIO Client (`mc`) installed locally or executed via Docker
#   - MINIO_ROOT_USER and MINIO_ROOT_PASSWORD exported (e.g. via `op run`)
#
# Usage:
#   OLIN_ARCHIVE_HOST=olin-caxitl.lan op run --env-file=.env -- \
#     ./platforms/truenas/minio-init-buckets.sh [--dry-run]
# ==============================================================================

set -euo pipefail

MINIO_HOST="${OLIN_ARCHIVE_HOST:-olin-caxitl.lan}"
MINIO_PORT="${OLIN_MINIO_PORT:-9000}"
MINIO_SCHEME="${OLIN_MINIO_SCHEME:-http}"
MINIO_ENDPOINT="${MINIO_SCHEME}://${MINIO_HOST}:${MINIO_PORT}"
MC_ALIAS="olin-caxitl"
DRY_RUN=false

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        *)
            echo "Unknown option: $arg" >&2
            exit 1
            ;;
    esac
done

echo "========================================================"
echo " Olin Nelhuayotl - MinIO S3 Bucket Initialization"
echo " Endpoint: ${MINIO_ENDPOINT} | Dry-run: ${DRY_RUN}"
echo "========================================================"

if [ "$DRY_RUN" = true ]; then
    echo "[DRY-RUN] mc alias set ${MC_ALIAS} ${MINIO_ENDPOINT} <MINIO_ROOT_USER> <MINIO_ROOT_PASSWORD>"
    echo "[DRY-RUN] mc mb --ignore-existing ${MC_ALIAS}/olin-terraform-state"
    echo "[DRY-RUN] mc version enable ${MC_ALIAS}/olin-terraform-state"
    echo "[DRY-RUN] mc mb --ignore-existing ${MC_ALIAS}/olin-simulations"
    echo "[DRY-RUN] mc mb --ignore-existing ${MC_ALIAS}/olin-engine-cache"
    exit 0
fi

if ! command -v mc >/dev/null 2>&1; then
    echo "Error: MinIO client 'mc' not found on PATH." >&2
    echo "Install from https://min.io/docs/minio/linux/reference/minio-mc.html" >&2
    exit 1
fi

: "${MINIO_ROOT_USER:?MINIO_ROOT_USER must be set (use op run)}"
: "${MINIO_ROOT_PASSWORD:?MINIO_ROOT_PASSWORD must be set (use op run)}"

mc alias set "$MC_ALIAS" "$MINIO_ENDPOINT" "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD" >/dev/null

echo "[1/3] Provisioning OpenTofu state bucket with versioning..."
mc mb --ignore-existing "${MC_ALIAS}/olin-terraform-state"
mc version enable "${MC_ALIAS}/olin-terraform-state"

echo "[2/3] Provisioning simulation artifact store bucket..."
mc mb --ignore-existing "${MC_ALIAS}/olin-simulations"

echo "[3/3] Provisioning game studio shared engine cache bucket..."
mc mb --ignore-existing "${MC_ALIAS}/olin-engine-cache"

echo "MinIO S3 buckets verified and ready."
