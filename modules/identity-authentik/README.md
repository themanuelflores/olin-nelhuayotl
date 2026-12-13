# Module: `identity-authentik`

Reusable **Authentik + PostgreSQL + Redis** identity provider module pre-wired for Olin Nelhuayotl's layered RBAC blueprint mounting strategy (`/blueprints/core` from `olin-nelhuayotl` + `/blueprints/workloads` from your private control repo).

## Features

- Enforces `service_healthy` dependency ordering on PostgreSQL before Authentik startup.
- Injects `OLIN_CONTROL_PLANE_HOST`, `OLIN_ARCHIVE_HOST`, and `OLIN_DOMAIN_SUFFIX` for core blueprint interpolation.
- Keeps all secrets (`AUTHENTIK_SECRET_KEY`, `PG_PASS_AUTHENTIK`, `PG_PASS_ROOT`) unresolved until `op run` runtime injection.
