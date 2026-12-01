variable "node_name" {
  description = "Formal Olin node identifier for the archive appliance."
  type        = string
  default     = "olin-caxitl"
}

variable "hostname" {
  description = "LAN hostname or IP address of the TrueNAS SCALE archive node."
  type        = string
}

variable "zfs_pool" {
  description = "Root ZFS pool name on TrueNAS SCALE (default: tank)."
  type        = string
  default     = "tank"
}

variable "minio_port" {
  description = "Port where the MinIO S3 API is served."
  type        = number
  default     = 9000
}

variable "minio_scheme" {
  description = "HTTP scheme for MinIO S3 endpoint (http or https)."
  type        = string
  default     = "http"
}

variable "manage_minio_buckets" {
  description = "When true, manage core S3 buckets via the MinIO OpenTofu provider."
  type        = bool
  default     = true
}

variable "s3_buckets" {
  description = "Map of S3 buckets to ensure on Olin Caxitl MinIO."
  type = map(object({
    acl        = optional(string, "private")
    versioning = optional(bool, false)
  }))
  default = {
    "olin-terraform-state" = {
      acl        = "private"
      versioning = true
    }
    "olin-simulations" = {
      acl        = "private"
      versioning = false
    }
    "olin-engine-cache" = {
      acl        = "private"
      versioning = false
    }
  }
}
