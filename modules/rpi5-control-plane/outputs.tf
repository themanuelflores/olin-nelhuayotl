output "node_name" {
  description = "Formal node identifier."
  value       = var.node_name
}

output "hostname" {
  description = "LAN hostname or IP of Olin Yacantli."
  value       = var.hostname
}

output "endpoints" {
  description = "Canonical control plane service endpoints consumed by compute nodes and workloads."
  value       = local.endpoints
}

output "onepassword_connect_url" {
  description = "1Password Connect API base URL for op CLI and External Secrets Operator."
  value       = local.endpoints.onepassword_connect_url
}

output "k3s_server_url" {
  description = "Kubernetes / k3s control plane API URL."
  value       = local.endpoints.k3s_server_url
}

output "node_labels" {
  description = "Standardized Olin capability labels for the Control Plane."
  value       = local.node_labels
}

output "blueprint_mounts" {
  description = "Layered Authentik blueprint volume mounts (public core + private workloads)."
  value       = local.blueprint_mounts
}
