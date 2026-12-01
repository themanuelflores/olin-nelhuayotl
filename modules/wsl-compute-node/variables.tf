variable "node_name" {
  description = "Formal Olin node identifier for the Tier 1 WSL2 RTX compute node."
  type        = string
  default     = "olin-tlanextli"
}

variable "hostname" {
  description = "LAN hostname or IP address of the Windows 11 / WSL2 node."
  type        = string
}

variable "control_plane_endpoints" {
  description = "Endpoints map output from modules/rpi5-control-plane."
  type        = map(string)
}

variable "minio_endpoint" {
  description = "S3 API endpoint URL output from modules/truenas-storage."
  type        = string
}

variable "gpu_model" {
  description = "Normalized GPU model identifier (e.g. rtx-4080)."
  type        = string
  default     = "rtx-4080"
}

variable "vram_gb" {
  description = "Total dedicated GPU VRAM in gigabytes."
  type        = number
  default     = 16
}

variable "llm_capable" {
  description = "Whether this node possesses modern RTX Tensor Cores suitable for LLM inference."
  type        = bool
  default     = true
}

variable "preemptible" {
  description = "Whether this workstation is subject to interactive gaming preemption."
  type        = bool
  default     = true
}

variable "orchestrator" {
  description = "Active orchestrator tier ('compose' or 'k3s')."
  type        = string
  default     = "compose"
}
