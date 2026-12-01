output "node_name" {
  description = "Formal node identifier."
  value       = var.node_name
}

output "node_labels" {
  description = "Standardized Olin capability labels for Kubernetes or inventory."
  value       = local.node_labels
}

output "capability_queues" {
  description = "Capability-based Celery queues subscribed to by this node."
  value       = local.capability_queues
}

output "nfs_mounts" {
  description = "Expected TrueNAS NFS mount definitions for this compute node."
  value       = local.nfs_mounts
}

output "worker_env_contract" {
  description = "Standardized environment contract exported to containers on this node."
  value       = local.worker_env_contract
}
