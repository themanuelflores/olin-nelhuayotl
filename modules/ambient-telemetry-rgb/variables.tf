variable "host" {
  description = "LAN hostname or IP of the node running the RGB webhook controller."
  type        = string
  default     = "olin-chicahualiztli.lan"
}

variable "openrgb_host" {
  description = "LAN or Tailscale hostname/IP of the workstation running OpenRGB SDK server (e.g. Olin Tlanextli)."
  type        = string
  default     = "olin-tlanextli.lan"
}

variable "openrgb_port" {
  description = "OpenRGB SDK server TCP port."
  type        = number
  default     = 6742
}

variable "http_port" {
  description = "Host HTTP port exposing the ambient RGB controller API & UI."
  type        = number
  default     = 3000
}

variable "domain_suffix" {
  description = "DNS suffix for Authentik OIDC authentication and reverse proxy."
  type        = string
  default     = "olin.lan"
}

variable "subdomain" {
  description = "Subdomain prefix for the RGB controller UI."
  type        = string
  default     = "rgb"
}

variable "controller_image" {
  description = "Container image for the ambient telemetry RGB controller."
  type        = string
  default     = "ghcr.io/olin-nelhuayotl/ambient-telemetry-rgb:latest"
}

variable "webhook_profiles" {
  description = "Map of cluster lifecycle states to ambient RGB hex colors or OpenRGB profile names."
  type        = map(string)
  default = {
    agent_active   = "#E6E6FA"
    compute_idle   = "Compute_Breathing"
    gaming_mode    = "Gaming_Profile"
    pipeline_error = "#FF3B30"
  }
}
