locals {
  connect_url = "http://${var.control_plane_host}:${var.api_port}"
  health_url  = "${local.connect_url}/v1/health"

  compose_spec = {
    networks = {
      (var.network_name) = {
        name   = var.network_name
        driver = "bridge"
      }
    }
    services = {
      op-connect-api = {
        image          = var.api_image
        container_name = "op_connect_api"
        restart        = "unless-stopped"
        ports = [
          "${var.api_port}:8080",
          "${var.tls_port}:8443",
        ]
        volumes = [
          "connect-data:/home/opuser/.op/data",
          "${var.credentials_host_path}:/home/opuser/.op/1password-credentials.json:ro",
        ]
        environment = [
          "XDG_DATA_HOME=/home/opuser",
        ]
        networks = [var.network_name]
      }
      op-connect-sync = {
        image          = var.sync_image
        container_name = "op_connect_sync"
        restart        = "unless-stopped"
        volumes = [
          "connect-data:/home/opuser/.op/data",
          "${var.credentials_host_path}:/home/opuser/.op/1password-credentials.json:ro",
        ]
        environment = [
          "XDG_DATA_HOME=/home/opuser",
        ]
        networks = [var.network_name]
      }
    }
    volumes = {
      connect-data = {}
    }
  }

  # Bridge output directly compatible with modules/k8s-core-addons (ESO)
  eso_store_config = {
    onepassword_connect_host = local.connect_url
    cluster_secret_store     = "onepassword-connect"
    token_env_var            = "OP_CONNECT_TOKEN"
  }

  # Sanitized placeholder reference map for private op.env templates
  op_env_template = {
    OP_CONNECT_HOST  = local.connect_url
    OP_CONNECT_TOKEN = "op://<vault>/<item>/1PasswordConnect/Token"
  }
}
