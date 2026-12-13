output "connect_url" {
  description = "Base HTTP URL of the 1Password Connect API server."
  value       = local.connect_url
}

output "health_url" {
  description = "Healthcheck endpoint for the Universal 3-Point Cluster Handshake."
  value       = local.health_url
}

output "eso_store_config" {
  description = "Connection parameters bridging 1Password Connect to Kubernetes External Secrets Operator (modules/k8s-core-addons)."
  value       = local.eso_store_config
}

output "op_env_template" {
  description = "Placeholder environment references for private op.env files."
  value       = local.op_env_template
}

output "compose_yaml" {
  description = "Rendered Docker Compose YAML for self-hosted 1Password Connect API + Sync."
  value       = yamlencode(local.compose_spec)
}
