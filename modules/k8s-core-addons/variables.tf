variable "enable_external_secrets" {
  description = "Deploy External Secrets Operator (ESO) via Helm."
  type        = bool
  default     = true
}

variable "eso_chart_version" {
  description = "Pinned External Secrets Operator Helm chart version."
  type        = string
  default     = "0.10.7"
}

variable "eso_namespace" {
  description = "Kubernetes namespace for External Secrets Operator."
  type        = string
  default     = "external-secrets"
}

variable "onepassword_connect_host" {
  description = "URL of the 1Password Connect API server on Olin Yacantli (e.g. http://olin-yacantli.lan:8080)."
  type        = string
}

variable "onepassword_connect_token" {
  description = "1Password Connect bearer token (supply via op run / TF_VAR_onepassword_connect_token)."
  type        = string
  sensitive   = true
}

variable "onepassword_vaults" {
  description = "Optional map of 1Password vault names to lookup priority integers for ClusterSecretStore."
  type        = map(number)
  default     = {}
}

variable "enable_nvidia_device_plugin" {
  description = "Deploy the NVIDIA Kubernetes Device Plugin for RTX/CUDA GPU scheduling."
  type        = bool
  default     = true
}

variable "nvidia_device_plugin_version" {
  description = "Pinned NVIDIA device plugin Helm chart version."
  type        = string
  default     = "0.17.0"
}
