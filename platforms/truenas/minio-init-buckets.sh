#!/usr/bin/env bash
# ==============================================================================
# Olin Nelhuayotl - TrueNAS MinIO S3 Bucket Initialization (Olin Caxitl)
# ==============================================================================
# Idempotently initializes the core S3 buckets on TrueNAS MinIO:
#   - olin-terraform-state : Versioned remote state backend for OpenTofu/Terragrunt
#   - olin-simulations     : Zero-payload Celery artifact exchange bucket
#   - olin-engine-cache    : Shared Unreal DDC / Godot asset cache bucket
#   - loki-chunks          : Loki S3 chunk storage bucket
#
# Execution Mode:
#   - Automatically prefers Docker (`pgsty/mc:latest`, since official Docker Hub
#     `minio/mc` was retired and Homebrew `minio-mc` can SIGSEGV on Apple Silicon
#     macOS via go-m1cpu) when --docker is passed, on macOS, or if native `mc`
#     is absent.
#
# Prerequisites:
#   - Docker (recommended) OR native Linux `mc`
#   - MINIO_ROOT_USER and MINIO_ROOT_PASSWORD exported (e.g. via `op run`)
#
# Usage:
#   OLIN_ARCHIVE_HOST=olin-caxitl.lan op run --no-masking --env-file=op.env -- \
#     ./platforms/truenas/minio-init-buckets.sh [--docker] [--dry-run]
# ==============================================================================

set -euo pipefail

MINIO_HOST="${OLIN_ARCHIVE_HOST:-olin-caxitl.lan}"
MINIO_PORT="${OLIN_MINIO_PORT:-9000}"
MINIO_SCHEME="${OLIN_MINIO_SCHEME:-http}"
MINIO_ENDPOINT="${MINIO_SCHEME}://${MINIO_HOST}:${MINIO_PORT}"
MC_ALIAS="olin-caxitl"
MC_DOCKER_IMAGE="${OLIN_MC_IMAGE:-pgsty/mc:latest}"
USE_DOCKER=false
DRY_RUN=false

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --docker) USE_DOCKER=true ;;
        *)
            echo "Unknown option: $arg" >&2
            echo "Usage: $0 [--docker] [--dry-run]" >&2
            exit 1
            ;;
    esac
done

# Auto-select Docker mc on macOS (avoids Homebrew minio-mc Apple Silicon SIGSEGV) or if mc missing
if [ "$USE_DOCKER" = false ]; then
    if [ "$(uname -s)" = "Darwin" ] || ! command -v mc >/dev/null 2>&1; then
        if command -v docker >/dev/null 2>&1; then
            USE_DOCKER=true
        fi
    fi
fi

echo "========================================================"
echo " Olin Nelhuayotl - MinIO S3 Bucket Initialization"
echo " Endpoint: ${MINIO_ENDPOINT} | Mode: $([ "$USE_DOCKER" = true ] && echo "docker (${MC_DOCKER_IMAGE})" || echo "native mc") | Dry-run: ${DRY_RUN}"
echo "========================================================"

if [ "$DRY_RUN" = true ]; then
    echo "[DRY-RUN] mc alias set ${MC_ALIAS} ${MINIO_ENDPOINT} <MINIO_ROOT_USER> <MINIO_ROOT_PASSWORD>"
    echo "[DRY-RUN] mc mb --ignore-existing ${MC_ALIAS}/olin-terraform-state"
    echo "[DRY-RUN] mc version enable ${MC_ALIAS}/olin-terraform-state"
    echo "[DRY-RUN] mc mb --ignore-existing ${MC_ALIAS}/olin-simulations"
    echo "[DRY-RUN] mc mb --ignore-existing ${MC_ALIAS}/olin-engine-cache"
    echo "[DRY-RUN] mc mb --ignore-existing ${MC_ALIAS}/loki-chunks"
    exit 0
fi

: "${MINIO_ROOT_USER:?MINIO_ROOT_USER must be set (use op run)}"
: "${MINIO_ROOT_PASSWORD:?MINIO_ROOT_PASSWORD must be set (use op run)}"

if [ "$USE_DOCKER" = true ]; then
    docker run --rm \
        -e MINIO_ENDPOINT="$MINIO_ENDPOINT" \
        -e MINIO_ROOT_USER \
        -e MINIO_ROOT_PASSWORD \
        -e MC_ALIAS="$MC_ALIAS" \
        --entrypoint /bin/sh "$MC_DOCKER_IMAGE" -c '
            set -e
            mc alias set "$MC_ALIAS" "$MINIO_ENDPOINT" "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD" >/dev/null
            mc mb --ignore-existing "${MC_ALIAS}/olin-terraform-state"
            mc version enable "${MC_ALIAS}/olin-terraform-state"
            mc mb --ignore-existing "${MC_ALIAS}/olin-simulations"
            mc mb --ignore-existing "${MC_ALIAS}/olin-engine-cache"
            mc mb --ignore-existing "${MC_ALIAS}/loki-chunks"
            mc ls "${MC_ALIAS}"
            mc version info "${MC_ALIAS}/olin-terraform-state"
        '
    echo "MinIO S3 buckets verified and ready."
    exit 0
fi

if ! command -v mc >/dev/null 2>&1; then
    echo "Error: Neither 'mc' nor 'docker' is available on PATH." >&2
    exit 1
fi

mc alias set "$MC_ALIAS" "$MINIO_ENDPOINT" "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD" >/dev/null

echo "[1/4] Provisioning OpenTofu state bucket with versioning..."
mc mb --ignore-existing "${MC_ALIAS}/olin-terraform-state"
mc version enable "${MC_ALIAS}/olin-terraform-state"

echo "[2/4] Provisioning simulation artifact store bucket..."
mc mb --ignore-existing "${MC_ALIAS}/olin-simulations"

echo "[3/4] Provisioning game studio shared engine cache bucket..."
mc mb --ignore-existing "${MC_ALIAS}/olin-engine-cache"

echo "[4/4] Provisioning Loki log chunk bucket..."
mc mb --ignore-existing "${MC_ALIAS}/loki-chunks"

echo "MinIO S3 buckets verified and ready."
