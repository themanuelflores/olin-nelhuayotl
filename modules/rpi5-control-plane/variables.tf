variable "node_name" {
  description = "Formal Olin node identifier for the ARM64 control plane."
  type        = string
  default     = "olin-yacantli"
}

variable "hostname" {
  description = "LAN hostname or IP address of the control plane node."
  type        = string
}

variable "domain_suffix" {
  description = "Internal DNS suffix for homelab services (e.g. olin.lan)."
  type        = string
  default     = "olin.lan"
}

variable "redis_port" {
  description = "Redis broker port."
  type        = number
  default     = 6379
}

variable "onepassword_connect_port" {
  description = "1Password Connect API port."
  type        = number
  default     = 8080
}

variable "authentik_port" {
  description = "Authentik server HTTP port."
  type        = number
  default     = 9000
}

variable "tempo_otlp_grpc_port" {
  description = "Grafana Tempo OTLP gRPC ingest port."
  type        = number
  default     = 4317
}

variable "k3s_api_port" {
  description = "Kubernetes / k3s API server port."
  type        = number
  default     = 6443
}

variable "orchestrator" {
  description = "Active orchestrator tier ('compose' or 'k3s')."
  type        = string
  default     = "compose"

  validation {
    condition     = contains(["compose", "k3s"], var.orchestrator)
    error_message = "orchestrator must be either 'compose' or 'k3s'."
  }
}
