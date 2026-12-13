locals {
  endpoints = {
    mws_url         = "https://wiki.${var.domain_suffix}"
    mws_local_url   = "http://${var.host}:${var.tiddlywiki_port}"
    mcp_server_url  = "http://${var.host}:${var.mcp_port}"
    weaviate_url    = "http://${var.control_plane_host}:${var.weaviate_port}"
    ai_gateway_url  = "http://${var.ai_gateway_host}:6666"
    ollama_endpoint = "http://${var.ai_gateway_host}:11434"
  }

  rbac_policies = {
    mws_read  = "policy-knowledge-read"
    mws_write = "policy-knowledge-write"
  }

  mws_service = {
    tiddlywiki = {
      image          = var.mws_image
      container_name = "tiddlywiki"
      restart        = "unless-stopped"
      user           = "1000:1000"
      working_dir    = "/app/tiddlywiki"
      environment = {
        DATABASE_URL = "postgresql://tiddlywiki:$${PG_PASS_TIDDLYWIKI}@${var.control_plane_host}:5432/tiddlywiki"
      }
      volumes = ["${var.wiki_data_dir}:/app/tiddlywiki"]
      ports   = ["${var.tiddlywiki_port}:8080"]
    }
  }

  mcp_service = var.enable_mcp_server ? {
    mws-mcp-server = {
      image          = var.mcp_server_image
      container_name = "mws_mcp_server"
      restart        = "unless-stopped"
      ports          = ["${var.mcp_port}:8000"]
      environment = {
        DATABASE_URL             = "postgresql://tiddlywiki:$${PG_PASS_TIDDLYWIKI}@${var.control_plane_host}:5432/tiddlywiki"
        OLLAMA_HOST              = local.endpoints.ollama_endpoint
        WRAPPER_GATEWAY_URL      = local.endpoints.ai_gateway_url
        WEAVIATE_URL             = local.endpoints.weaviate_url
        WEAVIATE_COMPUTE_API_KEY = "$${WEAVIATE_COMPUTE_API_KEY}"
      }
      depends_on = ["tiddlywiki"]
    }
  } : {}

  weaviate_service = var.enable_weaviate ? {
    weaviate = {
      image          = "cr.weaviate.io/semitechnologies/weaviate:latest"
      container_name = "weaviate"
      restart        = "unless-stopped"
      hostname       = "node1"
      ports          = ["${var.weaviate_port}:8080", "50051:50051"]
      environment = {
        LIMIT_RESOURCES                         = "true"
        CLUSTER_HOSTNAME                        = "node1"
        QUERY_DEFAULTS_LIMIT                    = 25
        AUTHENTICATION_ANONYMOUS_ACCESS_ENABLED = "false"
        AUTHENTICATION_APIKEY_ENABLED           = "true"
        AUTHENTICATION_APIKEY_ALLOWED_KEYS      = "$${WEAVIATE_COMPUTE_API_KEY}"
        AUTHENTICATION_APIKEY_USERS             = "$${WEAVIATE_COMPUTE_API_USER}"
        AUTHENTICATION_OIDC_ENABLED             = "true"
        AUTHENTICATION_OIDC_ISSUER              = "https://auth.${var.domain_suffix}/application/o/weaviate/"
        AUTHENTICATION_OIDC_CLIENT_ID           = "weaviate"
        AUTHENTICATION_OIDC_USERNAME_CLAIM      = "preferred_username"
        AUTHENTICATION_OIDC_GROUPS_CLAIM        = "groups"
        PERSISTENCE_DATA_PATH                   = "/var/lib/weaviate"
      }
      volumes = ["${var.weaviate_data_dir}:/var/lib/weaviate"]
      command = ["--host", "0.0.0.0", "--port", "8080", "--scheme", "http"]
    }
  } : {}

  compose_spec = {
    services = merge(local.mws_service, local.mcp_service, local.weaviate_service)
  }
}
