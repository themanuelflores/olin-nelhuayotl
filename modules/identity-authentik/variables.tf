variable "control_plane_host" {
  description = "LAN hostname or IP of the control plane node hosting Authentik (Olin Yacantli)."
  type        = string
  default     = "olin-yacantli.lan"
}

variable "archive_host" {
  description = "LAN hostname or IP of the archive node referenced by core proxy blueprints (Olin Caxitl)."
  type        = string
  default     = "olin-caxitl.lan"
}

variable "domain_suffix" {
  description = "DNS suffix for Authentik OIDC issuers and proxy external hosts."
  type        = string
  default     = "olin.lan"
}

variable "authentik_image" {
  description = "Upstream Authentik container image tag."
  type        = string
  default     = "ghcr.io/goauthentik/server:2026.2"
}

variable "postgres_image" {
  description = "PostgreSQL container image backing Authentik."
  type        = string
  default     = "postgres:16-alpine"
}

variable "redis_image" {
  description = "Redis container image for Authentik cache and Celery broker."
  type        = string
  default     = "redis:alpine"
}

variable "core_blueprints_dir" {
  description = "Host path containing Olin Nelhuayotl public core RBAC blueprints (mounted read-only)."
  type        = string
  default     = "/opt/olin/blueprints/core"
}

variable "workload_blueprints_dir" {
  description = "Host path containing private workload Authentik blueprints (mounted read-only)."
  type        = string
  default     = "/opt/olin/blueprints/workloads"
}

variable "postgres_data_dir" {
  description = "Persistent host directory for PostgreSQL data."
  type        = string
  default     = "/srv/olin/postgres"
}

variable "http_port" {
  description = "Host HTTP port for Authentik."
  type        = number
  default     = 9000
}

variable "https_port" {
  description = "Host HTTPS port for Authentik."
  type        = number
  default     = 9443
}

variable "network_name" {
  description = "External Docker network shared with control plane services."
  type        = string
  default     = "olin-control-net"
}
