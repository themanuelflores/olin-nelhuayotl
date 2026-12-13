variable "control_plane_host" {
  description = "LAN hostname or IP of the control plane node hosting 1Password Connect (Olin Yacantli)."
  type        = string
  default     = "olin-yacantli.lan"
}

variable "api_port" {
  description = "Host port exposing the 1Password Connect HTTP API."
  type        = number
  default     = 8080
}

variable "tls_port" {
  description = "Host port exposing the 1Password Connect HTTPS API."
  type        = number
  default     = 8443
}

variable "credentials_host_path" {
  description = "Absolute host path to the staged 1password-credentials.json file (chmod 600; never commit to Git)."
  type        = string
  default     = "/opt/1password/1password-credentials.json"
}

variable "network_name" {
  description = "Docker network shared by control plane bootstrap services."
  type        = string
  default     = "olin-control-net"
}

variable "api_image" {
  description = "Container image for 1Password Connect API."
  type        = string
  default     = "1password/connect-api:latest"
}

variable "sync_image" {
  description = "Container image for 1Password Connect Sync."
  type        = string
  default     = "1password/connect-sync:latest"
}
