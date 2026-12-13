locals {
  endpoints = {
    jupyterhub_url       = "https://jupyter.${var.domain_suffix}"
    jupyterhub_local_url = "http://${var.host}:${var.http_port}"
    oidc_issuer_url      = "https://auth.${var.domain_suffix}/application/o/jupyterhub/"
  }

  storage_mounts = [
    "/var/run/docker.sock:/var/run/docker.sock",
    "${var.data_dir}:/srv/jupyterhub/data",
    "${var.reproducible_storage_dir}:/mnt/olin/reproducible",
  ]

  rbac_policies = {
    access = "policy-platform-admin"
  }

  gpu_deploy = var.enable_gpu ? {
    deploy = {
      resources = {
        reservations = {
          devices = [
            {
              driver       = "nvidia"
              count        = 1
              capabilities = ["gpu"]
            }
          ]
        }
      }
    }
  } : {}

  compose_spec = {
    services = {
      jupyterhub = merge(
        {
          image          = var.jupyterhub_image
          container_name = "jupyterhub"
          hostname       = "jupyterhub"
          restart        = "unless-stopped"
          ports          = ["${var.http_port}:8000"]
          volumes        = local.storage_mounts
          environment = {
            JUPYTERHUB_OIDC_CLIENT_ID     = "$${JUPYTERHUB_OIDC_CLIENT_ID}"
            JUPYTERHUB_OIDC_CLIENT_SECRET = "$${JUPYTERHUB_OIDC_CLIENT_SECRET}"
            JUPYTERHUB_OIDC_ISSUER_URL    = local.endpoints.oidc_issuer_url
            JUPYTERHUB_CRYPT_KEY          = "$${JUPYTERHUB_CRYPT_KEY}"
          }
        },
        local.gpu_deploy,
      )
    }
  }
}
