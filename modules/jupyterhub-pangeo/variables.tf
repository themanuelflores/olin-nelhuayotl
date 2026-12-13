variable "host" {
  description = "LAN hostname or IP of the compute node running JupyterHub (Olin Chicahualiztli)."
  type        = string
  default     = "olin-chicahualiztli.lan"
}

variable "domain_suffix" {
  description = "DNS suffix for Authentik OIDC issuer and JupyterHub URL."
  type        = string
  default     = "olin.lan"
}

variable "jupyterhub_image" {
  description = "JupyterHub container image."
  type        = string
  default     = "quay.io/jupyterhub/jupyterhub:5"
}

variable "data_dir" {
  description = "Persistent host directory for JupyterHub state and user notebooks."
  type        = string
  default     = "/srv/olin/jupyterhub/data"
}

variable "reproducible_storage_dir" {
  description = "Tier 2 reproducible storage path mounted for scientific datasets (e.g. /mnt/tank/reproducible)."
  type        = string
  default     = "/mnt/tank/reproducible"
}

variable "http_port" {
  description = "Host HTTP port exposing JupyterHub."
  type        = number
  default     = 8888
}

variable "enable_gpu" {
  description = "Reserve an NVIDIA GPU for notebook containers."
  type        = bool
  default     = true
}
