# Olin Nelhuayotl — Layered Authentik RBAC Blueprints

This directory contains the **Core Infrastructure RBAC Blueprints** (`core/`) implementing Olin Nelhuayotl's 3-tier identity hierarchy:

![Olin Nelhuayotl 3-Tier Authentik RBAC Hierarchy](../../docs/diagrams/rbac-hierarchy.svg)

1. **Tier 1 — Functional Personas (`01_roles.yaml`):**
   * `role:platform-admin` — Superuser across all nodes, GPU locks, and secrets.
   * `role:studio-member` — **Read-only collaborator** (wiki/docs read, Grafana viewer, S3 archive read-only, standard rate-limited LLM).
   * `service:autonomous-agent` — Scoped machine identity for Celery workers, LangGraph/Jakintsua agents, and IDE integrations.
   * `role:guest-viewer` — Minimal sandboxed guest access.
2. **Tier 2 — Hardware Capabilities (`02_hardware_access.yaml`):**
   * `cap:accelerator-high`, `cap:accelerator-standard`, `cap:archive-storage-rw`, `cap:archive-storage-ro`.
3. **Tier 3 — Service Scopes & Core Infrastructure Apps (`02_hardware_access.yaml`, `03_infra_apps.yaml`):**
   * `scope:llm:*`, `scope:knowledge:*`, `scope:hardware:ambient-control`, plus Grafana OIDC and TrueNAS Archive proxy definitions.

---

## Layered Mounting Strategy (Public Core + Private Workloads)

Mount this directory read-only alongside your private workload blueprints from `olin-live` inside the Authentik server and worker containers on `Olin Yacantli`:

```yaml
services:
  authentik-worker:
    environment:
      OLIN_CONTROL_PLANE_HOST: olin-yacantli.lan
      OLIN_ARCHIVE_HOST: olin-caxitl.lan
      OLIN_DOMAIN_SUFFIX: olin.lan
    volumes:
      - /opt/olin/blueprints/core:/blueprints/core:ro
      - /opt/olin/blueprints/workloads:/blueprints/workloads:ro
```

Authentik recursively discovers every `*.yaml` file under `/blueprints/` and reconciles them idempotently without wiping existing users or passwords.

---

## Authoring Notes & Verification (Authentik 2026.2+)

- **OAuth2 Scope Mappings:** Authentik's built-in OAuth2 scope mappings are `goauthentik.io/providers/oauth2/scope-openid`, `scope-profile`, and `scope-email`. Do **not** reference `!Find [authentik_providers_oauth2.scopemapping, [scope_name, groups]]` — no separate `groups` scope mapping exists by default because `scope-profile` already includes the `groups` claim.
- **Verify All Layered Blueprints Reconciled Cleanly:**
  ```bash
  docker exec authentik_server ak shell -c "
  from authentik.blueprints.models import BlueprintInstance
  for b in BlueprintInstance.objects.filter(path__regex=r'^(core|workloads)/').order_by('path'):
      print(f'{b.status:12s} {b.path}')
  "
  ```
