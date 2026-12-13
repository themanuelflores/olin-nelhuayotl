variable "control_plane_host" {
  description = "LAN hostname or IP of the observability host (Olin Yacantli)."
  type        = string
  default     = "olin-yacantli.lan"
}

variable "archive_host" {
  description = "LAN hostname or IP of the MinIO S3 archive host for Loki chunk storage (Olin Caxitl)."
  type        = string
  default     = "olin-caxitl.lan"
}

variable "domain_suffix" {
  description = "Internal or homelab DNS suffix used for Grafana OIDC URLs."
  type        = string
  default     = "olin.lan"
}

variable "arch" {
  description = "Target CPU architecture for Grafana Alloy ('arm64' or 'amd64')."
  type        = string
  default     = "arm64"

  validation {
    condition     = contains(["arm64", "amd64"], var.arch)
    error_message = "arch must be either 'arm64' or 'amd64'."
  }
}

variable "data_root" {
  description = "Host root directory for Prometheus and Tempo persistent data."
  type        = string
  default     = "/srv/olin/observability"
}

variable "config_root" {
  description = "Host directory containing rendered observability configuration files."
  type        = string
  default     = "/opt/olin/observability"
}

variable "loki_bucket" {
  description = "MinIO S3 bucket name for Loki log chunks."
  type        = string
  default     = "loki-chunks"
}

variable "prometheus_retention" {
  description = "Prometheus TSDB retention duration."
  type        = string
  default     = "180d"
}

variable "timezone" {
  description = "IANA timezone for telemetry collectors."
  type        = string
  default     = "UTC"
}

variable "network_name" {
  description = "External Docker network shared with control plane services."
  type        = string
  default     = "olin-control-net"
}

variable "enable_pihole_exporter" {
  description = "Include pihole-exporter in the rendered stack."
  type        = bool
  default     = true
}

variable "enable_redis_exporter" {
  description = "Include redis-exporter in the rendered stack."
  type        = bool
  default     = true
}

variable "enable_gpu_exporter" {
  description = "Emit nvidia_gpu_exporter service snippet for GPU compute nodes."
  type        = bool
  default     = false
}
