variable "enable_external_secrets" {
  description = "Deploy External Secrets Operator (ESO) namespace and Helm release (CRDs)."
  type        = bool
  default     = true
}

variable "enable_cluster_secret_store" {
  description = "Create the 1Password Connect token Secret and ESO ClusterSecretStore. Set false in stage 1 and true in a dependent Terragrunt unit so ESO CRDs exist before plan."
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
  default     = ""
}

variable "onepassword_connect_token" {
  description = "1Password Connect bearer token (supply via op run / TF_VAR_onepassword_connect_token)."
  type        = string
  sensitive   = true
  default     = ""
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

variable "nvidia_runtime_class_name" {
  description = "Optional Kubernetes RuntimeClass name for the NVIDIA device plugin (e.g. 'nvidia' on containerd/k3s GPU nodes)."
  type        = string
  default     = ""
}

variable "nvidia_node_selector" {
  description = "Optional nodeSelector restricting the NVIDIA device plugin DaemonSet to GPU-equipped nodes (recommended on mixed ARM64/GPU clusters)."
  type        = map(string)
  default     = {}
}

variable "nvidia_time_slicing_replicas" {
  description = "Number of logical GPU time-slicing replicas advertised per physical NVIDIA GPU. Set to 1 (default) to disable time-slicing; set > 1 (e.g., 4) to allow multiple pods to share a single GPU."
  type        = number
  default     = 1

  validation {
    condition     = var.nvidia_time_slicing_replicas >= 1
    error_message = "nvidia_time_slicing_replicas must be >= 1."
  }
}
