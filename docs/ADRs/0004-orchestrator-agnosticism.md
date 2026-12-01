# ADR 0004: Orchestrator Agnosticism (Dockhand/Compose Reference to Kubernetes/k3s)

* **Status:** Accepted
* **Date:** 2026-11-30

## Context

The initial homelab implementation deploys stacks via **Dockhand + Docker Compose** with runtime 1Password CLI injection (`op run`). While Dockhand and Compose offer minimal operational overhead for a solo operator, future studio growth or multi-node GPU scheduling may benefit from **Kubernetes (`k3s`)** with the NVIDIA GPU Operator and External Secrets Operator (ESO).

## Decision

Decouple the **Olin Nelhuayotl Topology Specification** from any single container orchestrator:

1. **Tier 1 (Reference Working Model): Dockhand + Docker Compose**
   * Lightweight, low memory footprint on ARM64 Raspberry Pi 5 and TrueNAS SCALE 24.10+.
   * Dynamic secrets resolved via `op run --no-masking --env-file=.env -- docker compose ...`.
2. **Tier 2 (Future Production Target): Kubernetes / `k3s`**
   * Node taxonomy maps directly to Kubernetes node labels (`node.olin.network/role`, `gpu.nvidia.com/model`, `olin.network/preemptible`) and taints (`olin.network/preemptible=true:PreferNoSchedule`).
   * Secrets resolve through the **External Secrets Operator (ESO)** using a single `ClusterSecretStore` connected to the 1Password Connect server on `Olin Yacantli`.
3. **Shared Contracts Across Orchestrators:**
   * Authentik Blueprints (RBAC), 1Password Connect (Secrets), MinIO S3 (Payloads & State), and capability-based Celery queues remain identical regardless of whether containers are scheduled by Compose or `k3s`.

## Consequences

* **Positive:** You can operate comfortably on Dockhand/Compose today and transition individual workloads or nodes to `k3s` on your own timeline without rewriting application code, RBAC rules, or storage datasets.
* **Trade-off:** Platform modules (`modules/wsl-compute-node`, `modules/rpi5-control-plane`) expose orchestrator-neutral outputs (labels, endpoints, capability tags) alongside orchestrator-specific add-ons (`modules/k8s-core-addons`).
