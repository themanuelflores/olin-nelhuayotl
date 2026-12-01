# Node Capability Taxonomy Standard

Olin Nelhuayotl schedules workloads based on **declared node capabilities** rather than physical hostnames or operating systems.

---

## Hardware Tiers

| Tier | Role Identifier | Reference Node | Accelerator & Compute Profile | LLM Inference Allowed? | Preemptible? |
|---|---|---|---|---|---|
| **Tier 1** | `compute-accelerator` | `Olin Tlanextli` | AMD64 + Modern NVIDIA RTX (Ada Lovelace / Ampere+, Tensor Cores, 16GB+ VRAM) | **Yes** (Ollama, vLLM, TensorRT-LLM) | Yes (Workstation / Gaming Mode) |
| **Tier 2** | `compute-standard` | `Olin Chicahualiztli` | AMD64 + Legacy/Standard GPU (e.g., Pascal GTX 1080 Ti, FP32 CUDA) or CPU-only | **No** (Not suitable for modern FP16/BF16 Tensor Core LLMs) | No |
| **Tier 3** | `control-plane` | `Olin Yacantli` | ARM64 SBC (Raspberry Pi 5, 8GB+ RAM, NVMe) | **No** (Control plane & state only) | No (Always-on) |
| **Tier 4** | `storage-archive` | `Olin Caxitl` | AMD64 TrueNAS SCALE (3-tier ZFS pool + MinIO S3) | **No** (Storage & runner I/O only) | No (Always-on) |

---

## Standard Labels & Taints (Kubernetes / `k3s` & Inventory)

All node modules emit a canonical set of labels:

```yaml
# Tier 1: AI & High-Capacity Compute (e.g., Olin Tlanextli)
labels:
  node.olin.network/role: compute-accelerator
  gpu.nvidia.com/model: rtx-4080
  gpu.nvidia.com/vram: 16gb
  olin.network/llm-capable: "true"
  olin.network/preemptible: "true"
taints:
  - key: olin.network/preemptible
    value: "true"
    effect: PreferNoSchedule

# Tier 2: Standard Compute (e.g., Olin Chicahualiztli)
labels:
  node.olin.network/role: compute-standard
  gpu.nvidia.com/model: gtx-1080ti
  gpu.nvidia.com/vram: 11gb
  olin.network/llm-capable: "false"
  olin.network/preemptible: "false"

# Tier 3: Control Plane (e.g., Olin Yacantli)
labels:
  node-role.kubernetes.io/control-plane: "true"
  kubernetes.io/arch: arm64
  node.olin.network/role: control-plane

# Tier 4: Archive Storage (e.g., Olin Caxitl)
labels:
  node.olin.network/role: storage-archive
  olin.network/storage-engine: zfs
```

---

## Established 3-Tier Archive Storage Taxonomy (`Olin Caxitl`)

Storage datasets on TrueNAS SCALE (`tank/`) follow a strict lifecycle hierarchy so backups, ZFS record sizes, and compression match workload I/O profiles:

| Tier | ZFS Prefix | Replication Policy | Intended Workloads |
|---|---|---|---|
| **Tier 1** | `tank/persistent/` | **Must replicate externally** | `app_data`, `homelab` (`bin/op`, Dockhand), `docs` (MWS / zstd), `db_postgres_16k` (16k), `db_influx_64k` (64k), `logs_archive` (gzip-9), `media` (1M), MinIO OpenTofu state |
| **Tier 2** | `tank/reproducible/` | Regenerable from code/downloads | `sim_ocean_veros` (1M NetCDF runs), `models_llm` (1M Ollama/GGUF weights), `dataset_common_crawl` (RO), game engine Derived Data Caches |
| **Tier 3** | `tank/volatile/` | Disposable scratch space | `scratch_render` (compression=off for Blender/Godot renders), `tmp_downloads`, `test_sandbox_python` |

---

## Cross-Layer Capability Alignment

| Physical Tier | RBAC Capability (`Authentik`) | Celery Queue (`Redis`) | Kubernetes Selector |
|---|---|---|---|
| Tier 1 (RTX Accelerator) | `cap:accelerator-high` | `queue:accelerator-high` | `olin.network/llm-capable=true` |
| Tier 2 (Standard GPU/CPU) | `cap:accelerator-standard` | `queue:accelerator-standard` | `node.olin.network/role=compute-standard` |
| Distributed CPU Pool | `cap:accelerator-standard` | `queue:cpu-batch` | *(any compute node)* |
| Tier 4 (Archive Storage) | `cap:archive-storage-rw` / `-ro` | N/A (`s3://` URIs) | `node.olin.network/role=storage-archive` |
