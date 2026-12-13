output "endpoints" {
  description = "Canonical JupyterHub UI and Authentik OIDC issuer endpoints."
  value       = local.endpoints
}

output "storage_mounts" {
  description = "Volume mounts binding JupyterHub to persistent state and Tier 2 reproducible storage."
  value       = local.storage_mounts
}

output "rbac_policies" {
  description = "Authentik RBAC policy governing JupyterHub access."
  value       = local.rbac_policies
}

output "compose_yaml" {
  description = "Rendered Docker Compose YAML for containerized JupyterHub / Pangeo notebooks."
  value       = yamlencode(local.compose_spec)
}
