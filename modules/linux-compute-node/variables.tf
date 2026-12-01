variable "node_name" {
  description = "Formal Olin node identifier for the Tier 2 Linux compute node."
  type        = string
  default     = "olin-chicahualiztli"
}

variable "hostname" {
  description = "LAN hostname or IP address of the Linux compute node."
  type        = string
}

variable "control_plane_endpoints" {
  description = "Endpoints map output from modules/rpi5-control-plane."
  type        = map(string)
}

variable "archive_hostname" {
  description = "LAN hostname or IP of Olin Caxitl (TrueNAS SCALE) for NFS mounts."
  type        = string
}

variable "minio_endpoint" {
  description = "S3 API endpoint URL output from modules/truenas-storage."
  type        = string
}

variable "gpu_model" {
  description = "Normalized GPU model identifier (e.g. gtx-1080ti)."
  type        = string
  default     = "gtx-1080ti"
}

variable "vram_gb" {
  description = "Total dedicated GPU VRAM in gigabytes."
  type        = number
  default     = 11
}

variable "llm_capable" {
  description = "False for legacy Pascal/non-Tensor-core GPUs."
  type        = bool
  default     = false
}

variable "orchestrator" {
  description = "Active orchestrator tier ('compose' or 'k3s')."
  type        = string
  default     = "compose"
}
