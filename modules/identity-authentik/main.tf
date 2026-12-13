locals {
  endpoints = {
    authentik_url       = "https://auth.${var.domain_suffix}"
    authentik_local_url = "http://${var.control_plane_host}:${var.http_port}"
    oidc_issuer_base    = "https://auth.${var.domain_suffix}/application/o/"
    postgres_host       = var.control_plane_host
    redis_broker_url    = "redis://${var.control_plane_host}:6379/0"
  }

  blueprint_mounts = [
    "${var.core_blueprints_dir}:/blueprints/core:ro",
    "${var.workload_blueprints_dir}:/blueprints/workloads:ro",
  ]

  authentik_common_env = {
    AUTHENTIK_SECRET_KEY           = "$${AUTHENTIK_SECRET_KEY}"
    AUTHENTIK_POSTGRESQL__HOST     = "postgres"
    AUTHENTIK_POSTGRESQL__NAME     = "authentik"
    AUTHENTIK_POSTGRESQL__USER     = "authentik"
    AUTHENTIK_POSTGRESQL__PASSWORD = "$${PG_PASS_AUTHENTIK}"
    AUTHENTIK_REDIS__HOST          = "redis"
    OLIN_CONTROL_PLANE_HOST        = var.control_plane_host
    OLIN_ARCHIVE_HOST              = var.archive_host
    OLIN_DOMAIN_SUFFIX             = var.domain_suffix
  }

  compose_spec = {
    networks = {
      (var.network_name) = { external = true }
    }
    services = {
      postgres = {
        image   = var.postgres_image
        restart = "unless-stopped"
        environment = {
          POSTGRES_PASSWORD = "$${PG_PASS_ROOT}"
          POSTGRES_USER     = "authentik"
          POSTGRES_DB       = "authentik"
        }
        volumes = ["${var.postgres_data_dir}:/var/lib/postgresql/data"]
        ports   = ["5432:5432"]
        healthcheck = {
          test     = ["CMD-SHELL", "pg_isready -U authentik"]
          interval = "5s"
          timeout  = "5s"
          retries  = 5
        }
        networks = [var.network_name]
      }
      redis = {
        image          = var.redis_image
        container_name = "redis"
        restart        = "unless-stopped"
        command        = "--save 60 1 --loglevel warning"
        ports          = ["6379:6379"]
        networks       = [var.network_name]
      }
      authentik-server = {
        image          = var.authentik_image
        container_name = "authentik_server"
        restart        = "unless-stopped"
        command        = "server"
        environment    = local.authentik_common_env
        volumes        = local.blueprint_mounts
        ports          = ["${var.http_port}:9000", "${var.https_port}:9443"]
        depends_on = {
          postgres = { condition = "service_healthy" }
          redis    = { condition = "service_started" }
        }
        networks = [var.network_name]
      }
      authentik-worker = {
        image          = var.authentik_image
        container_name = "authentik_worker"
        restart        = "unless-stopped"
        command        = "worker"
        environment    = local.authentik_common_env
        volumes        = local.blueprint_mounts
        depends_on = {
          postgres = { condition = "service_healthy" }
          redis    = { condition = "service_started" }
        }
        networks = [var.network_name]
      }
    }
  }
}
