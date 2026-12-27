# Olin Nelhuayotl — Agent & Contributor House Rules

This document defines mandatory operational rules for humans and automated coding agents modifying or operating on **Olin Nelhuayotl**.

---

## Rule 1: Strict Public/Private Hygiene (Zero Secrets or Private Topology)

`olin-nelhuayotl` is a **public open-source repository**.

* **NEVER commit** credentials, API tokens, 1Password Connect JSON files, `.env` files, `*.tfvars`, or `*.tfstate` files.
* **NEVER hardcode** real home LAN IP addresses, personal domains, MAC addresses, or personal usernames. Use environment variables (`${OLIN_ARCHIVE_HOST}`, `${OLIN_CONTROL_PLANE_HOST}`), RFC 5737 documentation IPs (`192.0.2.x`, `198.51.100.x`), or generic `.lan` hostnames (`olin-yacantli.lan`).
* Personal live values, workload secrets, and private wiki datasets belong exclusively in a private control repository (e.g., `olin-live`) or dedicated private workload repositories.

---

## Rule 2: OpenTofu Enforcement via Terragrunt

* Always target **OpenTofu** (`terraform_binary = "tofu"` in `terragrunt.hcl`) rather than proprietary Terraform binaries.
* Keep modules in `modules/` purely declarative and parameterized; never couple module logic to a single machine's IP or operating system name.
* Maintain isolated state files per node and per service layer so powering down a preemptible workstation never locks or blocks control-plane changes.

---

## Rule 3: Dynamic Secret Injection Only

* For Docker Compose / Dockhand deployments, environment templates use **1Password Connect secret references** (`op://Vault/Item/Field`). Never run `docker compose --env-file .env` directly without `op run --no-masking --env-file=.env -- ...`.
* For Kubernetes / `k3s` deployments, use the **External Secrets Operator (ESO)** with a `ClusterSecretStore` pointing to 1Password Connect on `Olin Yacantli`. Workloads must consume native Kubernetes `Secret` objects.

---

## Rule 4: Capability-Based Naming (No OS-Coupled Queues or Roles)

* Never name Celery queues, Kubernetes labels, or Authentik RBAC groups after physical operating systems (e.g., avoid `windows-compute`, `ubuntu-gpu`).
* Always use capability taxonomy identifiers:
  * **Queues:** `queue:accelerator-high`, `queue:accelerator-standard`, `queue:cpu-batch`, `queue:agentic`
  * **RBAC Capabilities:** `cap:accelerator-high`, `cap:accelerator-standard`, `cap:archive-storage-rw`, `cap:archive-storage-ro`
  * **Personas:** `role:platform-admin`, `role:studio-member` (read-only), `service:autonomous-agent`, `role:guest-viewer`

---

## Rule 5: Preemption Resilience for Compute Workloads

Any distributed worker scheduled onto preemptible compute nodes (`Olin Tlanextli`) MUST implement:
* `task_acks_late = True`
* `task_reject_on_worker_lost = True`
* `worker_prefetch_multiplier = 1`
* Zero-payload broker messages (pass `s3://` URIs backed by `Olin Caxitl` MinIO rather than binary arrays over Redis).

---

## Rule 6: Idempotent Shell & Dotfile Hygiene

* All shell bootstrap scripts (`platforms/**/*.sh`) must be safe to re-run repeatedly without duplicating `$PATH` entries or shell profile blocks.
* Use `case ":$PATH:" in *":<dir>:"*) ;; *) export PATH="<dir>:$PATH" ;; esac` for PATH guards and always use `$HOME` instead of unexpanded `~` inside quoted strings.

---

## Rule 7: Authenticated AI Gateway Boundary (No Direct LLM Engine Exposure)

* **NEVER expose** raw local LLM inference engines (e.g., Ollama on port `:11434`) on a subdomain, reverse proxy, Ingress, or Gateway API `HTTPRoute`.
* All client and cross-node LLM requests MUST traverse an OIDC/RBAC-authenticating AI Gateway (`modules/ai-gateway` / Attach Gateway), which reaches the inference engine exclusively over a private internal container or pod network (`http://ollama:11434`).
* Avoid publishing raw inference ports on LAN/host interfaces once internal callers are routed through the authenticated AI Gateway.
