# ADR 0003: OpenTofu & Terragrunt Adoption with Local TrueNAS State

* **Status:** Accepted
* **Date:** 2026-11-30

## Context

A single-operator homelab that may evolve into a commercial indie game production studio requires Infrastructure as Code (IaC) that is:

1. **Free from licensing ambiguity** as internal hobbies scale into commercial work.
2. **Modular with isolated state**, so powering down a preemptible workstation (`Olin Tlanextli`) never blocks plans or applies on the control plane (`Olin Yacantli`) or archive node (`Olin Caxitl`).
3. **Zero cloud dependency**, keeping state files strictly on local infrastructure.

## Decision

1. **Standardize on OpenTofu:** Enforce `terraform_binary = "tofu"` in the root `terragrunt.hcl`. OpenTofu is a Linux Foundation project licensed under MPL 2.0, guaranteeing permanent open-source compatibility for personal and commercial studio operations.
2. **Orchestrate modules with Terragrunt:** Use Terragrunt to keep backend definitions DRY, declare explicit cross-node dependency graphs (`dependency` blocks), and isolate `.tfstate` files per node and per service.
3. **Host Remote State Locally on TrueNAS MinIO:** Store all OpenTofu state files in a versioned S3 bucket (`olin-terraform-state`) served by MinIO on `Olin Caxitl` (TrueNAS SCALE).
4. **Separate Public Modules from Private Live State:** Reusable modules live in this public repository (`olin-nelhuayotl/modules/`); real IPs, domains, and vault bindings live in a separate private control repository (`olin-live/live/`).

## Consequences

* **Positive:** Eliminates monolithic state locks and cloud S3 bills.
* **Positive:** Clean path to adopt existing homelab resources incrementally via `tofu import` without rebuilding from scratch.
* **Trade-off:** Requires bootstrapping the TrueNAS MinIO state bucket before running `terragrunt apply` on downstream layers.
