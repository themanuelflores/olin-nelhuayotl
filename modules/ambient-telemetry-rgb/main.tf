locals {
  endpoints = {
    ui_url      = "https://${var.subdomain}.${var.domain_suffix}"
    webhook_url = "http://${var.host}:${var.http_port}/api/rgb"
    oidc_issuer = "https://auth.${var.domain_suffix}/application/o/remote-rgb-lights/"
  }

  rbac_policies = {
    control = "policy-ambient-hardware-control"
    admin   = "policy-platform-admin"
  }

  webhook_contract = {
    endpoint = local.endpoints.webhook_url
    method   = "POST"
    profiles = var.webhook_profiles
  }

  compose_spec = {
    services = {
      ambient-telemetry-rgb = {
        image          = var.controller_image
        container_name = "ambient_telemetry_rgb"
        restart        = "unless-stopped"
        ports          = ["${var.http_port}:3000"]
        environment = {
          NODE_ENV           = "production"
          OPENRGB_HOST       = var.openrgb_host
          OPENRGB_PORT       = var.openrgb_port
          OIDC_ISSUER        = local.endpoints.oidc_issuer
          OIDC_CLIENT_ID     = "remote-rgb-lights"
          OIDC_CLIENT_SECRET = "$${REMOTE_RGB_LIGHTS_OIDC_CLIENT_SECRET}"
          OIDC_REDIRECT_URI  = "https://${var.subdomain}.${var.domain_suffix}/api/auth/callback"
          JWT_SECRET         = "$${JWT_SECRET}"
        }
      }
    }
  }
}
