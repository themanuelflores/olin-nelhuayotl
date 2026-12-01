# ADR 0001: Nahuatl Node Nomenclature & Infrastructure Decoupling

* **Status:** Accepted
* **Date:** 2026-11-30

## Context

Previously, homelab infrastructure definitions lived inside application repositories (such as `deuchainn-lorategia`) and referenced machines by operating system or hardware brands (`windows-compute`, `ubuntu-compute`, `rpi5-state`, `truenas-archive`).

As workloads diversified (geoscience simulations, local LLMs, non-linear knowledge graphs, and future indie game studio pipelines), coupling machine roles to specific OS names or application names created brittle scripts, duplicated Compose files, and OS-specific RBAC groups.

## Decision

1. **Extract the physical network topology into a standalone framework:** **Olin Nelhuayotl** (*Nahuatl:* *Olin* = movement/motion, *Nelhuayotl* = root/foundation).
2. **Assign formal role-based Nahuatl names prefixed with `Olin` to each hardware archetype:**
   * **Olin Tlanextli** (*Light / Radiance*): Tier 1 AI & High-Capacity Accelerator Compute (modern RTX/Tensor-core GPU, preemptible workstation).
   * **Olin Chicahualiztli** (*Strength / Vigor*): Tier 2 Standard Compute (legacy/general CUDA or CPU batch workers).
   * **Olin Yacantli** (*Vanguard / Guide*): Tier 3 Control Plane & Core State (low-power always-on ARM64 node hosting broker, identity, secrets, and telemetry).
   * **Olin Caxitl** (*Vessel / Receptacle*): Tier 4 Storage Archive (TrueNAS SCALE ZFS storage appliance and S3 object backend).
3. **Decouple scheduling and logical roles from physical OS hostnames:**
   * Workloads schedule against capability labels and capability queues (`queue:accelerator-high`, `cap:accelerator-high`), never OS names.
   * **Physical OS hostnames remain untouched.** The Nahuatl `Olin *` names are **logical role aliases** bound via Pi-hole local DNS (`CNAME`/A records) or private `olin-live` Terragrunt inputs (`hostname = "<your-existing-machine>"`). Swapping which physical hardware fills a role requires updating a single DNS record or variable—never renaming host operating systems.

## Consequences

* **Positive:** Replacing an underlying OS or hardware unit requires updating only that node's descriptor in the private live repo—zero changes to downstream application pipelines.
* **Positive:** Enables `olin-nelhuayotl` to be published as a clean, open-source public infrastructure framework while private live topology and domain code stay separate.
* **Trade-off:** Contributors must familiarize themselves with the 4-node taxonomy table documented in the root README.
