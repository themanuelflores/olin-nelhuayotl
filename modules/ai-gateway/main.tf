locals {
  endpoints = {
    gateway_url     = "https://gateway.${var.domain_suffix}"
    gateway_lan_url = "http://${var.llm_node_host}:${var.gateway_port}"
    ollama_url      = "http://${var.llm_node_host}:${var.ollama_port}"
    searxng_url     = "http://${var.llm_node_host}:${var.searxng_port}"
    oidc_issuer     = "https://auth.${var.domain_suffix}/application/o/wrapper-gateway/"
  }

  rbac_policies = {
    standard = "policy-llm-standard"
    admin    = "policy-platform-admin"
  }

  base_services = {
    ollama = {
      image          = var.ollama_image
      container_name = "ollama"
      restart        = "unless-stopped"
      ports          = ["${var.ollama_port}:11434"]
      environment = {
        OLLAMA_MODELS = "/home/ollama/.ollama"
      }
      volumes = ["${var.models_dir}:/home/ollama/.ollama"]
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
    }
    ai-gateway = {
      image          = var.gateway_image
      container_name = "ai_gateway"
      restart        = "unless-stopped"
      depends_on     = ["ollama"]
      ports          = ["${var.gateway_port}:8080"]
      environment = {
        OIDC_ISSUER                 = local.endpoints.oidc_issuer
        OIDC_AUD                    = "$${ATTACH_GATEWAY_AUDIENCE}"
        MEM_BACKEND                 = "weaviate"
        WEAVIATE_URL                = "http://${var.control_plane_host}:8081"
        WEAVIATE_OIDC_CLIENT_SECRET = "$${WEAVIATE_OIDC_CLIENT_SECRET}"
        WEAVIATE_OIDC_CLIENT_SCOPE  = "$${WEAVIATE_OIDC_CLIENT_SCOPE}"
        ENGINE_URL                  = "http://ollama:11434"
        REDIS_URL                   = "redis://${var.control_plane_host}:6379/0"
      }
    }
  }

  optional_searxng = var.enable_searxng ? {
    searxng = {
      image          = var.searxng_image
      container_name = "searxng"
      restart        = "unless-stopped"
      ports          = ["${var.searxng_port}:8080"]
      environment = {
        SEARXNG_LIMITER = "false"
        SEARXNG_SECRET  = "$${SEARXNG_SECRET}"
        UWSGI_WORKERS   = 2
        UWSGI_THREADS   = 4
      }
      volumes = ["./searxng-settings.yml:/etc/searxng/settings.yml:ro"]
    }
  } : {}

  compose_spec = {
    services = merge(local.base_services, local.optional_searxng)
  }
}
