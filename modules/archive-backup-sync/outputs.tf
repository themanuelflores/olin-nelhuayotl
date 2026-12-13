output "endpoints" {
  description = "UrBackup Web UI and Syncthing Web UI endpoints on Olin Caxitl."
  value       = local.endpoints
}

output "zfs_dataset_bindings" {
  description = "ZFS dataset and mount bindings managed by this archive backup & sync stack."
  value       = local.zfs_dataset_bindings
}

output "compose_yaml" {
  description = "Rendered Docker Compose YAML for TrueNAS SCALE UrBackup ZFS and Syncthing."
  value       = yamlencode(local.compose_spec)
}
