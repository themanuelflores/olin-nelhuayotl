output "node_name" {
  description = "Formal node identifier."
  value       = var.node_name
}

output "node_labels" {
  description = "Standardized Olin capability labels for Kubernetes or inventory."
  value       = local.node_labels
}

output "node_taints" {
  description = "Kubernetes taints applied for preemptible workstation scheduling."
  value       = local.node_taints
}

output "capability_queues" {
  description = "Capability-based Celery queues subscribed to by this node."
  value       = local.capability_queues
}

output "worker_env_contract" {
  description = "Standardized environment contract exported to containers on this node."
  value       = local.worker_env_contract
}
