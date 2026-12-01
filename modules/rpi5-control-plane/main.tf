locals {
  endpoints = {
    redis_broker_url        = "redis://${var.hostname}:${var.redis_port}/0"
    redis_result_backend    = "redis://${var.hostname}:${var.redis_port}/1"
    onepassword_connect_url = "http://${var.hostname}:${var.onepassword_connect_port}"
    authentik_url           = "http://${var.hostname}:${var.authentik_port}"
    authentik_oidc_issuer   = "http://${var.hostname}:${var.authentik_port}/application/o/"
    otlp_grpc_endpoint      = "http://${var.hostname}:${var.tempo_otlp_grpc_port}"
    k3s_server_url          = "https://${var.hostname}:${var.k3s_api_port}"
  }

  node_labels = {
    "node-role.kubernetes.io/control-plane" = "true"
    "kubernetes.io/arch"                    = "arm64"
    "node.olin.network/role"                = "control-plane"
    "olin.network/orchestrator"             = var.orchestrator
  }

  blueprint_mounts = {
    core      = "/opt/olin/blueprints/core:/blueprints/core:ro"
    workloads = "/opt/olin/blueprints/workloads:/blueprints/workloads:ro"
  }
}
