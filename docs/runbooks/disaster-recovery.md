# Disaster Recovery & In-Place State Migration ("Strangler Fig")

This runbook covers both **safely adopting an existing running homelab** into Olin Nelhuayotl without downtime and **recovering from node loss**.

---

## 1. Sacred State vs. Disposable State

| Category | Components | Recovery Strategy |
|---|---|---|
| **Sacred State** (Preserve) | TrueNAS `tank/persistent/` ZFS datasets, Authentik PostgreSQL database on `Olin Yacantli`, 1Password Vaults & Connect credentials, MultiWikiServer (Eolas) notes | ZFS snapshots + external replication + `pg_dumpall` + Git backups |
| **Disposable State** (Recreate) | Running Docker containers, Docker networks, Redis ephemeral cache, Prometheus/Loki in-flight buffers, compute worker containers | Re-provision declaratively via OpenTofu/Terragrunt or Compose |

---

## 2. Pre-Migration Safety Net (15 Minutes)

Before adopting existing infrastructure into Olin Nelhuayotl:

1. **Snapshot TrueNAS (`Olin Caxitl`):**
   Take a recursive ZFS snapshot of `tank/persistent` named `pre-olin-migration-YYYYMMDD`.
2. **Dump Control Plane PostgreSQL (`Olin Yacantli`):**
   ```bash
   docker exec -t <postgres-container> pg_dumpall -c -U authentik \
     > ~/authentik_backup_pre_migration.sql
   ```
3. **Verify 1Password Backup:**
   Confirm `1password-credentials.json` and your Connect API token are backed up in your 1Password vault.

---

## 3. Strangler Fig In-Place Adoption Order

Adopt the cluster node by node without wiping running databases:

1. **WSL Host (`Olin Tlanextli`):** Install `platforms/wsl/` scripts and update the Windows Task Scheduler watcher. *(Zero downtime)*
2. **Archive Node (`Olin Caxitl`):** Verify 3-tier ZFS datasets (`bootstrap-datasets.sh`) and create the versioned `olin-terraform-state` MinIO bucket (`minio-init-buckets.sh`). *(Zero downtime)*
3. **Control Plane RBAC (`Olin Yacantli`):** Mount `/opt/olin/blueprints/core` alongside `/opt/olin/blueprints/workloads` in Authentik and restart `authentik-worker`. Authentik reconciles new personas (`role:platform-admin`, `role:studio-member`) idempotently without removing existing users or passwords.
4. **Compute Queues:** Update Celery workers to subscribe to capability queues (`queue:accelerator-high`, `queue:accelerator-standard`, `queue:cpu-batch`).
5. **OpenTofu Adoption:** Import existing MinIO buckets or managed resources using `tofu import` rather than recreating them.

---

## 4. Node Recovery Playbooks

* **Lost `Olin Tlanextli` or `Olin Chicahualiztli` (Compute Node):** Re-run the respective `platforms/` bootstrap script and re-join the cluster. Zero permanent data resides on compute nodes.
* **Lost `Olin Yacantli` (Control Plane):** Flash OS to replacement ARM64 SBC, run `platforms/rpi5/bootstrap-rpi5.sh`, restore `1password-credentials.json`, restore latest `pg_dumpall` into PostgreSQL, and re-apply Authentik blueprints.
* **Lost `Olin Caxitl` (Archive Node):** Restore `tank/persistent/` from off-site/external ZFS replication target; regenerate `tank/reproducible/` (models & simulations) and `tank/volatile/` on demand.
