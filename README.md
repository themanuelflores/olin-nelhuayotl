# Olin Nelhuayotl

> *Nahuatl:* **Olin** (Movement / Motion) · **Nelhuayotl** (Root / Foundation / Essence)

**Olin Nelhuayotl** is a modular, workload-agnostic homelab and small-studio infrastructure framework built on **OpenTofu**, **Terragrunt**, **Authentik**, and **1Password Connect**.

It separates physical hardware capability provision from application workload execution—allowing heterogeneous consumer and server hardware (Windows 11/WSL2 gaming workstations, headless Linux GPU nodes, ARM64 single-board computers, and TrueNAS SCALE storage appliances) to operate as a unified, resilient compute fabric.

---

## Core Design Principles

1. **Workload Agnosticism:** Nodes advertise capabilities (`accelerator-high`, `accelerator-standard`, `control-plane`, `storage-archive`) rather than hosting hardcoded application assumptions.
2. **Capability-Gated Scheduling:** High-VRAM LLM inference and heavy physics are strictly scoped to modern RTX/Tensor-core compute nodes.
3. **Zero-Loss WSL2 Preemption:** Dual-purpose Windows gaming workstations automatically release 100% of GPU VRAM and WSL2 RAM on game launch and resume distributed jobs seamlessly upon exit.
4. **Orchestrator Independence:** Supports **Dockhand + Docker Compose** as a lightweight reference model alongside a clean migration path to **Kubernetes (`k3s`)** with the **External Secrets Operator (ESO)**.
5. **100% Open-Source IaC:** Enforces **OpenTofu** (MPL 2.0) via **Terragrunt** with isolated per-node state stored locally on TrueNAS MinIO S3—zero cloud vendor lock-in and zero licensing ambiguity from hobbyist lab to indie studio.
6. **Public Framework / Private Live State:** This repository contains zero personal IPs, credentials, or private datasets. All live deployments consume these modules from a separate private control repository (e.g., `olin-live`).

---

## Node Taxonomy & Nomenclature

| Formal Node Name | Nahuatl Meaning | Infrastructure Role | Reference Hardware | Workload Capabilities |
|---|---|---|---|---|
| **Olin Tlanextli** | *Light / Radiance* | Tier 1: AI & High-End Compute | Windows 11 / WSL2 (NVIDIA RTX, Ada Lovelace, 16GB+ VRAM) | Local LLMs (Ollama), heavy 3D physics, preemptible workstation |
| **Olin Chicahualiztli** | *Strength / Vigor* | Tier 2: Standard Compute | Ubuntu Linux x86_64 (Legacy CUDA / FP32 GPU) | Numerical interpolation, tectonics, scraping, batch workers |
| **Olin Yacantli** | *Vanguard / Guide* | Tier 3: Control Plane & State | ARM64 SBC (Raspberry Pi 5) | Redis broker, PostgreSQL, Authentik RBAC, 1Password Connect, Observability |
| **Olin Caxitl** | *Vessel / Receptacle* | Tier 4: Archive & Persistent Storage | TrueNAS SCALE (3-tier ZFS pool) | MinIO S3 & OpenTofu state backend, NFS/SMB shares, Dockhand runner |

---

## Architecture Overview

```mermaid
graph TD
    subgraph Control["Control Plane — Olin Yacantli (ARM64 / RPi 5)"]
        Broker["Redis Broker"]
        Secrets["1Password Connect"]
        Auth["Authentik RBAC"]
        Obs["Prometheus · Tempo · Loki"]
    end

    subgraph Archive["Archive Node — Olin Caxitl (TrueNAS SCALE / ZFS)"]
        ZFS["3-Tier ZFS Pool<br/>persistent · reproducible · volatile"]
        S3["MinIO S3 + OpenTofu State"]
        Dockhand["Dockhand / Runner"]
    end

    subgraph HighCompute["Tier 1 Compute — Olin Tlanextli (Windows 11 / WSL2)"]
        Watcher["Host Game Preemption Watcher"]
        RTX["Modern RTX GPU (CUDA / Tensor Cores)"]
        LLM["LLMs · Heavy Physics · Preemptible Workers"]
    end

    subgraph StdCompute["Tier 2 Compute — Olin Chicahualiztli (Linux x86_64)"]
        GPU["Standard GPU (FP32 CUDA / CPU)"]
        Batch["Numerical · Raster · Search Workers"]
    end

    Secrets -.->|op:// or ESO| Dockhand
    Broker <==>|Capability Queues| LLM
    Broker <==>|Capability Queues| Batch
    LLM -->|s3:// URIs| S3
    Batch -->|s3:// URIs| S3
    Watcher -->|100% VRAM Release| LLM
```

---

## Repository Layout

```text
olin-nelhuayotl/
├── terragrunt.hcl                  # Root OpenTofu + local MinIO S3 remote state template
├── config/
│   ├── nodes.example.yml           # Sanitized declarative node inventory schema
│   └── blueprints/core/            # First-principles Authentik RBAC Blueprints
├── modules/                        # Reusable OpenTofu modules
│   ├── truenas-storage/            # 3-tier ZFS dataset & MinIO S3 management
│   ├── rpi5-control-plane/         # ARM64 control plane, Redis, 1Password Connect, k3s
│   ├── wsl-compute-node/           # Preemptible WSL2 RTX compute node descriptor
│   ├── linux-compute-node/         # Headless Ubuntu GPU compute node descriptor
│   ├── k8s-core-addons/            # ESO (1Password Connect), GPU device plugin, telemetry
│   └── services/                   # Optional Hobbyist & Studio Service Catalog modules
├── platforms/                      # Host conditioning scripts & daemons
│   ├── rpi5/                       # NVMe Gen3, cgroups, swap tuning, secrets directory
│   ├── wsl/                        # Windows host .wslconfig, game watcher, shell controls
│   ├── linux/                      # Headless NVIDIA drivers, container toolkit, NFS mounts
│   └── truenas/                    # 3-tier ZFS dataset verification, op CLI, MinIO buckets
├── examples/
│   └── olin-live/                  # Sanitized example of a private control repository
└── docs/
    ├── ADRs/                       # Architecture Decision Records
    ├── standards/                  # Node capability taxonomy & Celery worker contract
    └── runbooks/                   # Node conditioning checklists & disaster recovery
```

---

## Quickstart

1. **Condition each physical node** using the playbooks in [`platforms/`](platforms/) and verify against the [Node Conditioning Checklist](docs/runbooks/node-conditioning-checklist.md).
2. **Create a private control repository** (e.g., `olin-live`) modeled after [`examples/olin-live/`](examples/olin-live/) to store your real LAN IPs, private domain names, and 1Password vault references.
3. **Mount Core RBAC Blueprints** from [`config/blueprints/core/`](config/blueprints/core/) into Authentik on `Olin Yacantli` alongside your private workload blueprints.
4. **Provision platform layers** using Terragrunt with OpenTofu:
   ```bash
   export OLIN_ARCHIVE_HOST="olin-caxitl.lan"
   terragrunt run-all plan
   ```

---

## Documentation

* **Standards:**
  * [Node Capability Taxonomy](docs/standards/node-capability-taxonomy.md)
  * [Distributed Worker & Celery Execution Contract](docs/standards/worker-execution-contract.md)
* **Runbooks:**
  * [Node Conditioning Checklist (3-Point Handshake)](docs/runbooks/node-conditioning-checklist.md)
  * [Onboarding a WSL2 Compute Node](docs/runbooks/onboarding-wsl-node.md)
  * [Onboarding an ARM64 Control Plane (RPi 5)](docs/runbooks/onboarding-rpi5-node.md)
  * [Disaster Recovery & State Migration](docs/runbooks/disaster-recovery.md)
* **Architecture Decision Records (ADRs):**
  * [ADR 0001: Nahuatl Node Nomenclature](docs/ADRs/0001-nahuatl-node-nomenclature.md)
  * [ADR 0002: WSL2 Gaming Preemption Strategy](docs/ADRs/0002-wsl2-gaming-preemption-strategy.md)
  * [ADR 0003: OpenTofu & Terragrunt Adoption](docs/ADRs/0003-opentofu-terragrunt-adoption.md)
  * [ADR 0004: Orchestrator Agnosticism](docs/ADRs/0004-orchestrator-agnosticism.md)

---

## License

Licensed under the [MIT License](LICENSE).
