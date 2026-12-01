output "node_name" {
  description = "Formal node identifier."
  value       = var.node_name
}

output "hostname" {
  description = "LAN hostname or IP of Olin Caxitl."
  value       = var.hostname
}

output "minio_endpoint" {
  description = "Full S3 API endpoint URL served by TrueNAS MinIO."
  value       = local.minio_endpoint
}

output "zfs_tiers" {
  description = "Canonical 3-tier ZFS mount paths on TrueNAS SCALE."
  value       = local.zfs_tiers
}

output "managed_buckets" {
  description = "List of MinIO S3 buckets managed by this module."
  value       = keys(minio_s3_bucket.core)
}

output "node_labels" {
  description = "Standardized Olin capability labels for the Archive Node."
  value = {
    "node.olin.network/role"           = "storage-archive"
    "olin.network/storage-engine"      = "zfs"
    "olin.network/storage-tier-layout" = "3-tier"
  }
}
